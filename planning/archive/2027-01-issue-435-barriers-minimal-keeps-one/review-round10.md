## Checklist read

- `code-check-infra.md`: in full
- `code-check-python.md`: in full
- `code-check-r.md`: 2 of 144 headings read, 142 not: A `data-raw/` script must load the source tree; Rscript reads a script as it runs
- `code-check-shell.md`: 0 of 81 headings read, 81 not: the last commit holds no shell
- `code-check-spatial.md`: 0 of 103 headings read, 103 not: the last commit changes comment lines alone
- `code-check.md`: the prose of all 14 Mechanisms, and 1 more heading (Documentation Staleness); 24 not

index, diff and changed files read from file

Reviewed as of commit b9a3224b; line numbers are that commit's.

## Clean

No issues found.

## Enumeration

41 entries. Every verdict was read at the source named; counts were taken again from the committed logs. No database was used: the last commit changes five comment lines and no code.

### 1. Where each part of `research/fwa_upstream_predicate.md` comes from (19)

"Both headers" means line 3 of the research file and lines 1-5 of `data-raw/fwa_upstream_checks_423.R`. "The 423 script" is that script, "the 435 script" `data-raw/barriers_minimal_435.R`, and "the 428 script" `data-raw/cluster_confluence_link_428.R`.

1. Opening, 569 rows with a local code outside the watershed code, 172 of them upstream of themselves: 423 script, section `counts`, `counts.tsv` (569, 172, and 0 with the local code under the watershed code). Both headers say so.
2. Table of the 4-argument form, 7 rows: 423 script, `truth.tsv`. All seven are there with the value printed. Both headers say so.
3. Table of the longer form, 11 rows: 423 script, `truth.tsv`. All are there with the value printed. Both headers say so.
4. Section on one line, 3,681 pairs on 1,695 lines: 435 script, `falling.tsv`. Its 1,730 rows are one per line and group; they sum to 3,681 pairs on 1,695 lines. Both headers say so.
5. The same section, 1,528 lines with ordinary codes throughout: `falling.tsv`, 1,528 by line. Both headers say so.
6. The same section, 7,197 barriers in each of link's two builds: 435 script, `reduction.tsv`, `none_below_old` sums to 7,197 in each. Both headers say so.
7. The same section, 57 places in 19 groups: 435 script, `back.tsv`, 57 distinct positions in 19 groups in each build. Both headers say so.
8. The same section holds no other count, so "every count in its section on one line" holds. Its two examples of codes are not counts, and the header does not claim them for either script.
9. `include_equivalents` and `tolerance`, the table and the sentences on two lines and on a tolerance of 0: 423 script, `truth.tsv`, the twelve rows at tolerance 1 and the two after them. Both headers say so.
10. Test fixtures: no count and no table; the text says what was run and when. Neither header claims it.
11. Missing codes, 328,961 and 208,189 rows: 423 script, `counts.tsv`. Both headers say so.
12. The two tables of missing codes and the table of placeholder rows: 423 script, `truth.tsv`, each cell there, upstream and downstream, in both forms. Both headers say so.
13. One code among placeholder rows, and no line holding both kinds: `counts.tsv` (1 and 0). Both headers say so.
14. Confluence step, the table's result column, 9 rows: 423 script, section `confluence`, `confluence.tsv`. All nine are there with the value printed. Both headers say so.
15. The same table, the column through 0.68.2: no log holds it, and the column's own heading says that. Neither header is contradicted.
16. Confluence step, 3,754 segments, 35 groups, 3,456, 3,751, 2,327, the seven groups named, 28 and 14: 423 script, `counts.tsv`, all equal. These are network counts of the confluence step, and the new header leaves them to its own script: it hands over only the step's counts on a link build and of two rivers' lines. Right.
17. Confluence step, the LFRA build (four clusters each of bull trout, chinook, coho and steelhead, none resting on the step, no flag changed): 428 script, the two `reach` and the two `compare` files. Both headers say so.
18. Confluence step, two rivers within 1 m (six of seven groups none, one place in LSKE, one segment of `910.784071`): 428 script, `rivers.csv` and `rivers_pairs.csv`. Both headers say so.
19. The dates of the research header: `truth.tsv` and `counts.tsv` are of 2026-12-31, `confluence.tsv` of 2027-01-01, and the logs of the 435 script were first committed on 2027-01-01. Hold.

### 2. Other places that say where the counts come from, or what the three scripts write (10)

20. The 423 script, lines 7-16, the list of its sections: each does what it says, and none claims a count of the section on one line. `counts` also takes the 569 and 172 of entry 1, which its list does not name; the list does not say it is complete.
21. The 423 script, "Each row of a log holds the value expected and the value measured": true of its three logs, and a rerun "says what moved" of those alone, which the new header now bounds.
22. The 423 script, the list of files written: the five files are in its log folder, and no other.
23. The 435 script, header: names its sections and its log folder, and the ten files there are the ones `log_write()` is called for. Its only word on origin is that it was "measured before the fix", which is right: it reduces by v0.68.1's statement and by the three steps.
24. The 428 script, header: two files per group and bundle and two for the rivers. The folder holds exactly those six.
25. The 428 script's "the seven groups where another river's code sorts above a one-label code at a mouth": the seven of `counts.tsv`. Holds.
26. The research file, lines 268-269, the 428 script and its folder: holds.
27. `research/README.md`: its rows name no script. `research/fwa_downstream_walk.md` names the script of its own counts, none of the three. Hold.
28. CLAUDE.md, NEWS.md, `R/utils.R` and `R/frs_cluster.R` point to the research file for the codes or the forms, and name none of the scripts. Hold.
29. `planning/backlog.md`, the entries for #423 and #428, say the 423 script makes every count and row the file keeps, and which values change with the guard. Plans under their own dates, both ticked; true of the file then.

### 3. Sentences of one side about what the other changed, not listed in rounds 8 and 9 (12)

30. The LFRA result of entry 17 was taken with the barrier reduction before #435. In LFRA the two reductions keep the same number for every species and bring nothing back (`reduction.tsv`, `back` 0 in its 18 rows), so #435 does not change what that build is cut at. The `bcfishpass` bundle is not in those logs; the text dates its run and names link's version.
31. `research/fwa_downstream_walk.md:12`, "The access walk does not yet: #439 has the stream": main changed no walk, and #439 is open and names the stream. Holds.
32. The research file, lines 124-125, the access walk does not guard against the trait of `fwa_downstream()`: as 31.
33. The research file, the table of which function calls which form: `frs_cluster()` still sends the longer form first and the 4-argument one for the confluence step, and `frs_barriers_minimal()` the longer one. Holds on both sides' code.
34. The comment on `.frs_cluster_up_pred()`, "on an empty code the call is never TRUE for a code under the cluster's own": follows from the saved 4-argument body, which refuses a watershed code under the local code. The section on one line is about the longer form and does not touch it.
35. The comment on `.frs_cluster_upstream()`, "8-arg `FWA_Upstream()` for positional precision": older than both sides. The branch's section says that form can answer from the codes on one line; the comment makes no claim that it cannot, and neither side changed what `frs_cluster()` does there.
36. The comments of `tests/testthat/test-frs_connectivity_wsg.R` on segments of code `100` in the 4-argument form, and on a segment not upstream of itself in the longer one: agree with the research tables. Main's new comments there and in `test-frs_cluster.R` speak of the parent step alone.
37. `tests/testthat/test-sql_baseline_323.R`, its helper and `data-raw/sql_baseline_323.R`: the frozen statements are those of the overlay, the clusters and the connectivity step. None is `frs_barriers_minimal()`'s, so "default calls send the frozen SQL" is not touched by the new reduction.
38. CLAUDE.md, the lists that name both functions (generic primitives, scratch tables, the architecture list): hold. The reduction's own temp tables are in the session's schema, not in the working one, and the list speaks of the `to` defaults.
39. `planning/backlog.md`, #432, "Not covered: ... another defect, which this sweep files as an issue of its own": that issue is #435, which this branch closes. Under its own date; true then.
40. The help of `frs_habitat_connect()`, `data-raw/parameters_fresh.R` and `research/bcfishpass_known_habitat.md` on the cluster checks: none speaks of barriers being reduced. The barrier sentences in them are about gradient classes and the bridge, which the branch does not change.
41. The comments of the 435 script, "`hi` is upstream of `lo`, as `frs_barriers_minimal()` asks it at 1 m", and of the branch's tests, "`fwa_upstream()` also answers from the codes there": main changed neither the call nor the function. Hold.

The script parses, and the commit changes no line of code in it. Private text in the lines the last two commits add: searched for home paths, private addresses, tailnet names, ports, passwords and environment files; none found.
