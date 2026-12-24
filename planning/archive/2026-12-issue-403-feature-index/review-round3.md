## Checklist read

- code-check-infra.md: in full
- code-check.md: the 14 headings under Mechanisms, "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it"; 23 of 39 not read
- code-check-r.md: 20 headings read (data-raw/ source tree, regenerated binaries, tests that do not run, `$` partial match, driver value types, `::text` comparison, check runs from a temp dir, three on `expect_message()`, row order, `sprintf("%g")`, `information_schema` lookup, `function(...)` mock, `pkg::` in a test, zero-length `paste()`, `expect_gt()` info, helper between a roxygen block, Rscript reads as it runs, `read.delim()` quotes); 118 of 138 not read
- code-check-spatial.md: the 4 Freshwater Atlas headings on measures, main flow, code relations and mouths; 99 of 103 not read
- code-check-shell.md: headings only, 77 not read (the diff has no shell)
- index, diff and changed files read from file

## Claims

| # | place | claim | how checked | verdict |
|---|---|---|---|---|
| 1 | NEWS.md:3 | index now works on the table frs_feature_find() writes | ran its test file on the installed branch: 13 tests, 0 failed, 0 skipped | true |
| 2 | NEWS.md:3 | that table has no codes and the call stopped with a database error | ran main's function on such a table: column f.wscode_ltree does not exist | true |
| 3 | NEWS.md:3 | codes come from the segment the feature lies on | lookup join read; compared with .frs_enrich_breaks(parent = TRUE) in code and by its test | true |
| 4 | NEWS.md:3 | without changing the table | only SELECTs read `features`; test compares columns | true |
| 5 | NEWS.md:3 | the message counts features matched on their own line only: on no segment, or on one with no local code | six probes of the 4-argument functions with a NULL local code never gave TRUE, either direction; 0 province rows have a NULL wscode | true |
| 6 | NEWS.md:3 | no-id table indexed by row position, as the help said | main's help text: 'If the feature table has no ID column, uses row position' | true |
| 7 | NEWS.md:3 | absent named column, view with no id, table with one code each refused by name | code read, tests; view run by hand | true |
| 8 | NEWS.md:3 | refused before an existing output is dropped | check at line 118, DROP at 158; test with a kept output | true |
| 9 | NEWS.md:3 | a table with codes and an id gives the output it always has | statements from main's function and the branch's identical, 2 directions x with/without filter | true |
| 10 | R/frs_feature_index.R:23 | features table is only read | code read | true |
| 11 | R/frs_feature_index.R:23-25 | neither code column: takes the codes of its segment | lines 131-142 | true |
| 12 | R/frs_feature_index.R:25-28 | no segment (one past the top of its line, say) | edge run: 'past' counted | true |
| 13 | R/frs_feature_index.R:26-27 | one with no local code (many side channels) | 50,280 of 83,642 edge-1100 rows province-wide | true |
| 14 | R/frs_feature_index.R:27-28 | matched on its own blue line only, and a message counts both | as NEWS; test lines | true |
| 15 | R/frs_feature_index.R:28 | a table with one of the two columns is refused | line 284; test | true |
| 16 | R/frs_feature_index.R:36-39 | no feature_id and none named: ctid as text such as (0,1) | line 178; run | true |
| 17 | R/frs_feature_index.R:38-39 | holds only until the table is next written to | PostgreSQL ctid semantics | true |
| 18 | R/frs_feature_index.R:39 | a view has no such position | relkind check; run | true |
| 19 | R/frs_feature_index.R:39-40 | partitioned or inherited table can repeat one | probe: parent and child rows both (0,1) | true |
| 20 | R/frs_feature_index.R:40-41 | a named absent column is refused too | line 262 | true |
| 21 | R/frs_feature_index.R:81-82 | example: features_fish_obs from frs_feature_find() with col_id has feature_id | frs_feature_find() help and code | true |
| 22 | R/frs_feature_index.R:128-129 | no id: ctid carried; no codes: looked up | lines 130-142 | true |
| 23 | R/frs_feature_index.R:135-136 | codes written out once by the cast, kept in place by OFFSET | timed the two forms: 309 ms cast, 1,230 ms not | true |
| 24 | R/frs_feature_index.R:136 | 'the longer ones' are the ones stored out of line | BULK: median code length 31 characters in both sets; see finding 1 | FALSE |
| 25 | R/frs_feature_index.R:136 | about one in six in BULK | 5,682 of 32,472 rows (17.5 %) | true |
| 26 | R/frs_feature_index.R:137-138 | pointers read again for every segment and feature pair | 4x gap for the same join and count | true |
| 27 | R/frs_feature_index.R:138 | 4 to 5 times slower on that group | 4.0x with 170 features, both orders | true |
| 28 | R/frs_feature_index.R:151-152 | message: n of m matched on own line only, split in two | `off` and `uncoded` are disjoint by the FILTERs; run: 2 of 45, 2 and 0 | true |
| 29 | R/frs_feature_index.R:245-247 | columns read from an empty SELECT, so no failed query aborts a transaction | code; test runs inside a transaction | true |
| 30 | R/frs_feature_index.R:247-249 | argument folded, table's names not | line 261; run with upper case | true |
| 31 | R/frs_feature_index.R:263 | text: features X has no column Y (col_feature_id) | condition is exactly that | true |
| 32 | R/frs_feature_index.R:267 | ctid names one row only in a table or materialized view read alone | inheritance probe | true |
| 33 | R/frs_feature_index.R:275-277 | text: no id column and not a plain table | relkind r/m and no child | true |
| 34 | R/frs_feature_index.R:285-286 | text: carries one but not the other; give both or neither | line 284 | true |
| 35 | R/frs_feature_index.R:295-296 | b filtered features, l the segment, NULL where none | LEFT JOIN | true |
| 36 | R/frs_feature_index.R:296-297 | the rule is that of .frs_enrich_breaks(parent = TRUE) | same lead()/coalesce and bounds in R/frs_habitat.R | true |
| 37 | R/frs_feature_index.R:298-300 | segment runs to the next start; last ends at upstream_route_measure | SQL read; 0 duplicate starts in the province, so no double match | true |
| 38 | R/frs_feature_index.R:299 | upstream_route_measure can stop millimetres short | test's gap point exists in VICT | true |
| 39 | R/frs_feature_index.R:300-301 | that function alters its table, this one reads | ALTER/UPDATE there, none here | true |
| 40 | R/frs_feature_index.R:301-302 | filter applied to the features alone | subselect b; run with a filter | true |
| 41 | man/frs_feature_index.Rd | generated copy of the help | same sentences as the roxygen | true |
| 42 | tests/testthat/test-frs_feature_index.R (frozen SQL) | frozen from 0.63.1, before the lookup | main is 0.63.1; statements identical | true |
| 43 | tests/testthat/test-frs_feature_index.R (frozen SQL) | directions differ in name, comparison, function; filter follows the table | SQL read | true |
| 44 | tests/testthat/test-frs_feature_index.R (fixture) | VICT is the smallest group | 2,147 rows; next is LKEL, 2,382 | true |
| 45 | tests/testthat/test-frs_feature_index.R (fixture) | fi_truth holds codes of the segment each point was made on | fixture SQL read | true |
| 46 | tests/testthat/test-frs_feature_index.R (fixture) | m<id>: every 10th segment with a local code | fixture SQL read | true |
| 47 | tests/testthat/test-frs_feature_index.R (fixture) | gap: held by the lower segment, upper one's codes would lose it | fixture read; sweep site on the top rule | true |
| 48 | tests/testthat/test-frs_feature_index.R (fixture) | past: 10 m above the top of a line others join | chosen line 354121488 is joined by 1 other line | true |
| 49 | tests/testthat/test-frs_feature_index.R (fixture) | expected answer is by a join written there | SQL read | true |
| 50 | tests/testthat/test-frs_feature_index.R (find test) | only 'past' lies on no segment | message in the test and fixture | true |
| 51 | tests/testthat/test-frs_feature_index.R (find test) | the codes decide some of it, gap included | assertion read | true |
| 52 | tests/testthat/test-frs_feature_index.R (filter test) | with every feature on a segment nothing is said | passes | true |
| 53 | tests/testthat/test-frs_feature_index.R (refusals) | each names the table and comes before the DROP | three texts and code order | true |
| 54 | tests/testthat/test-frs_feature_index.R (refusals) | the query answering shows the transaction is usable | test read | true |
| 55 | tests/testthat/test-frs_feature_index.R (refusals) | the default's own name written out is a named column | !missing() | true |
| 56 | tests/testthat/test-frs_feature_index.R (side test) | a BULK side channel with no local code, and lines sharing its wscode | fixture SQL; passes | true |
| 57 | tests/testthat/test-frs_feature_index.R:510 | 'a long code' is what is read from TOAST | as the R comment; see finding 1 | FALSE |
| 58 | tests/testthat/test-frs_feature_index.R:510-512 | 4 to 5 times slower on BULK | timed 4.0x | true |
| 59 | tests/testthat/test-frs_feature_index.R:512 | answer is the same either way, so only the statement shows it | 25,700 pairs in both forms | true |
| 60 | dev/mutation_sweep_sites_feature_index.csv | 18 new sites: pattern once, function named | script over all 23 rows: 1 occurrence each, each mutant parses | true |
| 61 | data-raw/network_features_prefilter.R header | new form captures .frs_db_get(), v0.44.0 frs_db_query(), since #244 | v0.44.0 source line 256; branch lines 352-408; commit bf6b88e1 | true |
| 62 | data-raw/network_features_prefilter.R header | NF272_ALLOW_OTHERS=1 skips the refusal | code read | true |
| 63 | data-raw/network_features_exists.R | capture moved to .frs_db_get() | code read; its header names no function | true |
| 64 | data-raw/fwa_downstream_counts_399.R header | the next re-verification is a rerun of this script | its own 'What it does not derive' says otherwise; see finding 5 | unsupported |
| 65 | data-raw/fwa_downstream_counts_399.R header | one row per count: old value, new value, image | rows new since then hold an empty old value | true (blank where new) |
| 66 | data-raw/fwa_downstream_counts_399.R header, body | saves the 11-argument body and queries each thing the file says of it | tsv, 7 rows | true |
| 67 | data-raw/fwa_downstream_counts_399.R header, province | nested codes, side channels, two-code lines | tsv, 5 rows | true |
| 68 | data-raw/fwa_downstream_counts_399.R header, bulk | what the bulk section counts | code and 14 rows | true |
| 69 | data-raw/fwa_downstream_counts_399.R header, pairs | rule and fixture of the SKGT script, other groups, SKGT as control | fixture parsed from the same test file; 40,495 and 22 in both | true |
| 70 | data-raw/fwa_downstream_counts_399.R header, record | read from a kept log, not the database | code read | true |
| 71 | data-raw/fwa_downstream_counts_399.R header | does not derive timings, plan figures, fresh_default counts | no such row in any tsv | true |
| 72 | data-raw/fwa_downstream_counts_399.R header | usage, files written, replaces its own | code read | true |
| 73 | data-raw/fwa_downstream_counts_399.R header | session temp tables only; timeout 10 minutes | CREATE TEMP and pg_temp only; 600000 ms | true |
| 74 | data-raw/fwa_downstream_counts_399.R comments | PGHOSTADDR and PGSERVICE unset for the connect | code read | true |
| 75 | data-raw/fwa_downstream_counts_399.R bulk comment | bottom row of each line and first row returned on another line | SQL read | true |
| 76 | research/fwa_downstream_walk.md:3 | dates 2026-10-21 to 2026-12-24, each section says which | seven Verified lines read | true |
| 77 | research/fwa_downstream_walk.md:3 | PostgreSQL 17.5, PostGIS 3.5.2, GEOS 3.9.0 | tsv image column; still the running database | true |
| 78 | research/fwa_downstream_walk.md:3 | one row per count, and 'rerun it to verify the file again' | counts of fresh_default have no row; see finding 5 | unsupported |
| 79 | research/fwa_downstream_walk.md:9 | sections and saved body | files present | true |
| 80 | research/fwa_downstream_walk.md:9 | 10-argument form used where lines, measures and codes are passed | frs_cluster, frs_habitat, frs_near_river, frs_wsg_drainage, frs_network_features read | true |
| 81 | research/fwa_downstream_walk.md:9 | it passes its one FEATURE measure twice | the doubled argument is downstream_route_measure_a; see finding 2 | FALSE |
| 82 | research/fwa_downstream_walk.md:9 | so all of this holds for both | 11-argument body never reads upstream_route_measure_a | true |
| 83 | research/fwa_downstream_walk.md:9 | codes alone, as frs_feature_index(): 4-argument form | also frs_aggregate, frs_network, frs_network_downstream, frs_waterbody_network | true |
| 84 | research/fwa_downstream_walk.md:9 | that form has its own body and can differ on a side channel | tsv: TRUE against FALSE for one pair | true |
| 85 | research/fwa_downstream_walk.md:11 | origin with no local code joined to every ancestor's bottom row | tsv 2 of 2 | true |
| 86 | research/fwa_downstream_walk.md:12 | 17012154 at 4,595 m taken from 2,760 m | tsv | true |
| 87 | research/fwa_downstream_walk.md:13 | 1 in BULK, 2,013 main-flow rows province-wide | tsv | true |
| 88 | research/fwa_downstream_walk.md:14 | longer in most cases, shorter by 24 to 67 m in 6 of 2,462 | kept CSV: 217 positive, 6 negative (24.4 to 67.1), 2,462 rows | true |
| 89 | research/fwa_downstream_walk.md:15 | subltree() truncates | tsv | true |
| 90 | research/fwa_downstream_walk.md:19 | 32,472 segments, no breaks | tsv; my count | true |
| 91 | research/fwa_downstream_walk.md:19 | 17.8 km jump not found again | tsv 1.2, 1.8, 123.7, 17.7 | true |
| 92 | research/fwa_downstream_walk.md:21 | 2,426 rows with no local code, all side lines or placeholders | tsv 2,426 and 0 | true |
| 93 | research/fwa_downstream_walk.md:21 | 238 of 358; 50,280 of 83,642 | tsv; my count of 50,280 | true |
| 94 | research/fwa_downstream_walk.md:22 | 574 of 1,624 edge 1450 are side lines | tsv; my count | true |
| 95 | research/fwa_downstream_walk.md:22 | ALL connector rows lie inside the polygon whose key they carry | true of 3,227; 2 of 3,229 carry no key; see finding 3 | FALSE as 'all' |
| 96 | research/fwa_downstream_walk.md:22 | 'wholly' inside | 0 of the 3,227 fail ST_Covers() | true |
| 97 | research/fwa_downstream_walk.md:23 | longest jump from a main line with a local code is 1.2 km | tsv; no same-line gap over 100 m | true |
| 98 | research/fwa_downstream_walk.md:23 | notes put 17.8 km down to a stretch outside the group, no segment named | archived #259 findings line 75 | true |
| 99 | research/fwa_downstream_walk.md:23 | no such jump on this table | tsv; 0 BULK blue lines leave and re-enter the group | true |
| 100 | research/fwa_downstream_walk.md:23 | another possible cause, not shown; up to 124 km | tsv 123.7; worded as possible | true |
| 101 | research/fwa_downstream_walk.md:23 | frs_near_river() stopped starting from them after the figure was written | 7320a212 at 21:39, ac298967 at 22:08 | true |
| 102 | research/fwa_downstream_walk.md:28 | frs_near_river()'s statement does each thing described, no count held | ST_DWithin, row-above check, one walk per pair | true |
| 103 | research/fwa_downstream_walk.md:34 | timings, plans, segment counts of 2026-10-28; pairs and codes 2026-12-24 | 272 log; tsv | true |
| 104 | research/fwa_downstream_walk.md:34 | table timings come from the prefilter script | log columns | true |
| 105 | research/fwa_downstream_walk.md:34 | plan figures and single runs rest on the archived notes | 77,961 / 314 / 14.8 M found there | true |
| 106 | research/fwa_downstream_walk.md:34 | none taken again, server busy | accepted; both kept logs are smoke runs | true |
| 107 | research/fwa_downstream_walk.md:34 | 5,611 now against 6,183 then | 272 logs, both dates | true |
| 108 | research/fwa_downstream_walk.md:34 | script repaired, both forms one answer (SALR, anthropogenic) | 4 runs, one digest | true |
| 109 | research/fwa_downstream_walk.md:47-48 | no blue line carries two wscodes, 0 rows | tsv | true |
| 110 | research/fwa_downstream_walk.md:53-54 | 0 in CHWK, SAHD, UPET; 22 of 40,495; 1.00 M of 1.05 M | tsv; answer_pairs_skgt.tsv | true |
| 111 | research/fwa_downstream_walk.md:106 | 2026-10-29 figures from the exists script and log | log dates | true |
| 112 | research/fwa_downstream_walk.md:106 | seven of eight forms gave one answer, exists_base_sql not run | walks.tsv: 7 forms, one digest | true |
| 113 | research/fwa_downstream_walk.md:106 | read without sf since 0.58.0 (#244); times are of the earlier read | NEWS 0.58.0; bf6b88e1 is 2026-12-02 | true |
| 114 | research/fwa_downstream_walk.md:140 | GEOS section 2026-11-24, image probe | log folder; EMPTY at 1000 and 1500 on 3.9.0 | true |
| 115 | research/fwa_downstream_walk.md:142 | 3.9.0 was the local fwapg's image 'up to 2026-11' | header and tsv: the local fwapg ran 3.9.0 on 2026-12-24; see finding 4 | FALSE |
| 116 | CLAUDE.md, Network features | copy: no blue line carries two wscodes; 1.1-15x | tsv; October log, unchanged | true |
| 117 | research/README.md, this file's row | copy: what the file covers | carries no date or figure that moved | true |
| 118 | NEWS.md, older entry | copy: 238 of 358 side channels | tsv | true |
| 119 | tests/testthat/test-frs_network_features-local.R header | copy: 22 of 40,495 and 22 of 40,769 | answer_pairs_skgt.tsv | true |
| 120 | data-raw/network_features_answer_pairs.R header | copy: the same pairs | same | true |

Total: 120 claims; 113 true, 5 false, 2 unsupported.

## Findings

- **[severity: fragile]** R/frs_feature_index.R:136 and tests/testthat/test-frs_feature_index.R:510: both say the codes stored out of line are the long ones ("the longer ones (about one in six in BULK)", "A long code carried as it is"). Length does not separate them. In BULK the median code is 31 characters in both sets (mean 33 out of line, 32 inline), 10 to 21 % are out of line in every length band from 10 to 66 characters, and the longest codes (66 characters) are mostly inline. What separates them is the size of the row's geometry: every BULK row with a local code and 60 or more vertices has it out of line, and none with fewer than 40 does (medians 77 and 13). It matters because a reader who takes the cast out for a group or network with short codes, or tests its removal on short ones, gets the slowdown back. "One in six" and "4 to 5 times" both hold (17.5 %, 4.0 times). Reproduced with `pg_column_toast_chunk_id()`, code length and `ST_NPoints()` on BULK. Both sentences were written by an earlier round's fix.
  - **Rule:** code-check.md "A proxy is not the property"
- **[severity: fragile]** research/fwa_downstream_walk.md:9: the 10-argument form "passes its one feature measure twice to the 11-argument one". The doubled argument is the origin's: the body passes `downstream_route_measure_a, downstream_route_measure_a`, and `downstream_route_measure_b`, the feature's, once. The form has two measures, and this file uses "feature" for side b. A reader working out which side has a collapsed range from this sentence gets the wrong side. The conclusion ("all of this holds for both") is right, because the 11-argument body never reads `upstream_route_measure_a`. Reproduced from the installed function's source. Changed by an earlier round.
  - **Rule:** none
- **[severity: fragile]** research/fwa_downstream_walk.md:22: "All BULK connector rows lie wholly inside the polygon whose `waterbody_key` they carry". The count behind it covers the 3,227 edge 1400 and 1450 rows that have a key. BULK has 3,229: 17106875 and 17107794 (edge 1400, both main lines, 108 m and 150 m) have none. A walk that finds each connector's polygon by its key, relying on "all", gets nothing for those two. For the 3,227 the claim holds exactly (0 fail `ST_Covers()`). The sentence is older than the diff; its section was restamped as verified 2026-12-24.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** research/fwa_downstream_walk.md:142 against line 3: the GEOS section calls 3.9.0 "the local fwapg's image up to 2026-11", while the header, changed in an earlier round, and the image column of every database-derived tsv say the local fwapg ran 3.9.0 on 2026-12-24. It still does. A reader of the last section concludes the local database no longer has the empty-intersection fault and may trust a polygon intersection run on it. What ended in 2026-11 is `docker/`'s pinned image, not this database's.
  - **Rule:** code-check.md "Documentation Staleness"
- **[severity: fragile]** research/fwa_downstream_walk.md:3, and the first sentence of data-raw/fwa_downstream_counts_399.R: "one row per count" and "Rerun it to verify the file again" (the script: "the next re-verification of that file is a rerun of this script"). The same script header says it derives no timing, no plan figure and no `fresh_default` count, so the file's segment counts under "Prefiltering the feature side" and "Existence walks" (5,611 and 180,313 among them) have no row, and `record` only re-reads the October CSV. Someone who reruns it and restamps the file as told dates figures nobody took. The section dates limit the harm, so this is the weakest of the five. The header was changed by an earlier round.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

No defect found in the code. The lookup, the cast with `OFFSET 0`, the split count and message, the refusals and the two newest tests were read and run: views, NULL lines and measures, an empty table, a table with no id, extra columns named like the lookup's own, filters, an unqualified and an upper-case name. All 13 tests pass on the installed branch, and all 23 sweep patterns occur once and give code that parses (the sweep itself was not rerun).

Private text: the diff was searched for home paths, tailnet host names and addresses, and credentials; none found.
