# Code check, round 4: Backlog sweep 2026-12-30 (#427)

An enumeration, not a sample: 106 sentences and 25 places.

## Checklist read

- `code-check-infra.md`: in full.
- `code-check-python.md`: in full.
- `code-check-r.md`: 1 of 142 headings: "A CTE used once can re-run for every outer row". 141 not read.
- `code-check-shell.md`: 2 of 79 headings, the first 25 to 30 lines of each: "`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`", "A verification command can be shadowed by a shell function or alias". 77 not read.
- `code-check-spatial.md`: 2 of 103 headings: "A relation between FWA watershed codes is not a place", "FWA main flow is not edge type 1000 alone". 101 not read.
- `code-check.md`: 16 of 39 headings: the prose of all 14 under `## Mechanisms` (table rows skipped, very long lines cut at 600 to 700 characters), "Documentation Staleness", and the opening of "An assertion that matches an interpolated value cannot see the claim around it". 23 not read.
- Index: its first 6,000 characters in full, the rest by heading. The diff was read from the branch, and is byte for byte the copy given; the changed files were read in the checkout.

## Claims

### A. The sentences: 106

Split by a script, with no word filter: every added line of `planning/backlog.md` in the diff, less the sentences its removed lines already held (56); the live body of #428 (40); the added section of #423 (10). A clause after a semicolon is its own row, so some rows are parts of a sentence. Headings and table heads keep their number. "Again" and "run again" mean taken in this round, on a local fwapg, read only; the guard was run in a scratch copy, on session temp tables.

#### `planning/backlog.md`

| # | sentence | source | verdict |
|---|---|---|---|
| BL-1 | Verified: 2026-12-29 against 15 open issues | open list read now: 16, less #428, filed since | held |
| BL-2 | Produced by: a read of the one open issue this file did not place (#423), its premise checked a ... | the 4- and 11-argument bodies read again; the version is `DESCRIPTION` at that commit | held |
| BL-3 | the stream network counted for one-label watershed codes near a mouth, by watershed group; | counted again in this round | held |
| BL-4 | `frs_cluster()` run on made-up session temp tables for the case #423's third task asks about; | `findings.md`, "`frs_cluster()` on made-up tables"; run again in round 3 | held |
| BL-5 | every `.bkt_seg()` call in the tests read for two blue lines on one code (144 calls, none); | parsed in rounds 1, 2 and 3 | held |
| BL-6 | the fwapg checks move 13 and the #265 single wait on, and the reload move 22 waits on, read for ... | link#687, and fwapg#60 and fwapg#36 in the open list, read now: all open | held |
| BL-7 | a Plan review of the report, folded in | `review-plan.md` | held |
| BL-8 | the sweep's own issue, #427 | #427, open | held |
| BL-9 | \| - [ ] 22 \| #420 \| 28: the near-river checks name the discharge load they read (1 issue) \| ... | link#687 open; PR #426 merged 2026-12-29; `issuewaits` prints link#687 for move 22 | held |
| BL-10 | \| - [ ] 23 \| #423 \| 29: the record of the upstream function re-verified (1 issue) \| open \| ... | `list` reads it open in lane A; `lanes` prints `FREE` for all three pairs | held |
| BL-11 | \| 29 \| #423 \| the record of the upstream function re-verified: #423 \| 1 \| — \| likely \| o ... | the research file; `CLAUDE.md` and `R/utils.R` are the two places; `lanes` | held |
| BL-12 | Touches: `data-raw/near_river_check.R`, `data-raw/near_river_measure_check.R`, ... | `data-raw/near_river_load.R` is in the tree; the two folders are new | held |
| BL-13 | The table is one per database and link's runs read it, so the reload is NewGraphEnvironment/lin ... | link#687: rename the table aside, the owner's decision, and its last paragraph names fresh#420 | held |
| BL-14 | Merged with PR #426 on 2026-12-29: the helper, the stop, the output folders and the count. | round 2 (the pull request and both scripts); merge date read again | held |
| BL-15 | Left for this move, once NewGraphEnvironment/link#687 has reloaded the table: a run of both che ... | round 2 (stamp names in both scripts); #420, "Where it stands" | held |
| BL-16 | 29. | heading; matches the Order row | held |
| BL-17 | The record of the upstream function re-verified | heading; matches the Order row | held |
| BL-18 | - [ ] Carried by move 23, #423 | the Moves row | held |
| BL-19 | Touches: `research/fwa_upstream_predicate.md`, `research/README.md`, `CLAUDE.md`, `R/utils.R`, ... | every existing path is in the tree; what "Done when" edits is in the list | held |
| BL-20 | 423: the research file on `FWA_Upstream()` was verified on 2026-10-28, says its longer form was ... | the research file, header and both sentences | held |
| BL-21 | The first is #423's own: across blue lines the 8-argument call does not fall back to the 4-argu ... | run again: FALSE in the 8-argument call, TRUE in the 4-argument form, on `100` / `100.2`; `100` / `100` from the body | held |
| BL-22 | The second was found in this pass: the file says a one-label watershed code near a mouth is met ... | the research file, third section | held |
| BL-23 | Read on a local fwapg on 2026-12-29, 3,754 stream segments in 35 watershed groups have a one-la ... | counted again: 3,754 in 35 groups; `R/frs_cluster.R:146` | held |
| BL-24 | 3,456 of them are connectors (edge type 1450), and all but 3 are off the river's main line. | counted again: 3,456, and 3 on the main line | held |
| BL-25 | In 7 of those groups (BARR, CHWK, FRCN, INKR, KISP, LFRA, LSKE) another river's code sorts abov ... | counted again on rows with a local code: the same 7 groups; the 4-argument body | held |
| BL-26 | a table of several groups widens that. | `.frs_cluster_up_pred()` and its four uses: none names the group; run in round 2 | held |
| BL-27 | Run on made-up temp tables, a rearing cluster at the mouth of a line on code `100`, whose only ... | rounds 2 and 3, run | held |
| BL-28 | The placeholder codes sort above too: `999.1` on both codes returns TRUE. | run again: TRUE | held |
| BL-29 | The file is set right on that; | the third-section correction in "Done when" | held |
| BL-30 | the statement is not changed here, since link's runs reach `frs_cluster()`, and the sweep files ... | #428, open, not a fix yet: its first task now says the research file names it as the place it is decided | held |
| BL-31 | Every count and truth-table row the file keeps comes from one new script, which reads only and ... | `data-raw/fwa_downstream_counts_399.R:1-37`: temp tables only, its own log folder | held |
| BL-32 | The script saves the installed bodies of the 4-, 10- and 11-argument forms. | the three forms are installed (4, 10 and 11 arguments) | held |
| BL-33 | What the 11-argument body does where the two codes of the first segment differ, read on 2026-12 ... | the 11-argument body; run: 0.0005 m above FALSE, 0.001 m TRUE | held |
| BL-34 | a tributary whose watershed code is above the local code and not under it; | the 11-argument body; run: `100.3` TRUE | held |
| BL-35 | or the same watershed code with a larger local code, where the 4-argument form also accepts an ... | both bodies (`>` and `>=`); run | held |
| BL-36 | The two forms differ on a missing local code as well: a tributary with none is TRUE in the long ... | run again: TRUE and NULL | held |
| BL-37 | So `CLAUDE.md`'s technical note that placeholder and unmapped segments are never returned by ... | `CLAUDE.md:335`, `R/utils.R:1058-1061`, against both bodies of `fwa_upstream`; `fwa_downstream` in round 2 | held |
| BL-38 | The plan reads both functions before it rewords them, and changes no code: `R/utils.R` takes a ... | an instruction; the block is `@noRd`, so no help page moves | held |
| BL-39 | The arguments `include_equivalents` and `tolerance` are described too, since ... | `R/frs_barriers_minimal.R`, the DELETE: `false, <tolerance>` | held |
| BL-40 | No fixture built with `.bkt_seg()` relied on the first sentence: none of its 144 calls in the t ... | parsed in rounds 1, 2 and 3 | held |
| BL-41 | The plan reads the fixtures built another way (`tests/testthat/helper-near_river.R` and the inl ... | an instruction; `.nr_seg()` and inline inserts exist | held |
| BL-42 | Any check connects to a local fwapg by explicit arguments and writes nothing outside session te ... | an instruction; agrees with BL-31 | held |
| BL-43 | Done when: the file describes the 11-argument body from its text, for both cases of the first s ... | an acceptance item; round 2 checked each can be met. BL-48 names #428, whose first task allows both outcomes | held |
| BL-44 | both sentences are corrected; | an acceptance item; round 2 checked each can be met. BL-48 names #428, whose first task allows both outcomes | held |
| BL-45 | it says whether any test fixture relied on the first, from a read of them all; | an acceptance item; round 2 checked each can be met. BL-48 names #428, whose first task allows both outcomes | held |
| BL-46 | `CLAUDE.md`'s note and the comment in `R/utils.R` say what holds for each form; | an acceptance item; round 2 checked each can be met. BL-48 names #428, whose first task allows both outcomes | held |
| BL-47 | each truth-table row and count in it is printed by the script and logged; | an acceptance item; round 2 checked each can be met. BL-48 names #428, whose first task allows both outcomes | held |
| BL-48 | it says which groups a one-label code can reach another river in, and names the issue for the f ... | an acceptance item; round 2 checked each can be met. BL-48 names #428, whose first task allows both outcomes | held |
| BL-49 | the header's `Verified:` date is new and its status no longer says the longer form was only pro ... | an acceptance item; round 2 checked each can be met. BL-48 names #428, whose first task allows both outcomes | held |
| BL-50 | its row in `research/README.md` agrees; | an acceptance item; round 2 checked each can be met. BL-48 names #428, whose first task allows both outcomes | held |
| BL-51 | and the research-file check no longer flags it. | an acceptance item; round 2 checked each can be met. BL-48 names #428, whose first task allows both outcomes | held |
| BL-52 | Members: #423. | `members`; #423 | held |
| BL-53 | Singles, tracks and closures, 2026-12-29 | heading | held |
| BL-54 | - Tracks: gradient (`track:gradient`) keeps #391, #392 and #393; | labels of the seven issues read now | held |
| BL-55 | speed (`track:speed`) keeps #65, #167 and #275; | labels of the seven issues read now | held |
| BL-56 | package boundaries (`track:package-boundaries`) keeps #288. | labels of the seven issues read now | held |

#### #428, live body

| # | sentence | source | verdict |
|---|---|---|---|
| 428-1 | If we do it: a rearing cluster is kept only for spawning it connects to. | follows from the guard: run in round 2 | held |
| 428-2 | If we never do: a cluster at the mouth of a line on a top-level river can be kept by spawning o ... | the statement; run in rounds 2 and 3 | held |
| 428-3 | No stored flag was seen to rest on it. | `findings.md`, "Reach in one stored build"; read again in rounds 1 and 2 | held |
| 428-4 | Problem | heading | held |
| 428-5 | When a cluster starts within `confluence_m` (10 m) of its line's mouth, the upstream check also ... | `R/frs_cluster.R`, `.frs_cluster_up_pred()` | held |
| 428-6 | A code of one label, such as `100`, has no parent: `subpath()` returns the empty code, and ever ... | the statement; `''` as the first code run again | held |
| 428-7 | `FWA_Upstream()` then returns TRUE for any segment that has a local code, on any river whose co ... | run again: `200` TRUE, `900.1` with no local code NULL | held |
| 428-8 | Run on 2026-12-29 on made-up session temp tables, with `direction` as `"upstream"` and as ... | rounds 2 and 3, run in both directions | held |
| 428-9 | \| rearing cluster \| only spawning \| rearing \| | table head | held |
| 428-10 | \| on `100`, from 0 m \| on `900.100000` \| kept (wrong) \| | rounds 2 and 3, run in both directions | held |
| 428-11 | \| on `100`, from 1,000 m \| on `900.100000` \| removed \| | rounds 2 and 3, run in both directions | held |
| 428-12 | \| on `100.300000`, from 0 m \| on `900.100000` \| removed \| | rounds 2 and 3, run in both directions | held |
| 428-13 | How far it reaches | heading | held |
| 428-14 | - 3,754 stream segments have a one-label code and start within 10 m of a mouth. | counted again | held |
| 428-15 | 3,456 are connectors (edge type 1450). | counted again | held |
| 428-16 | - In a table of one watershed group, 7 groups hold such a segment and a second river whose code ... | counted again: the same 7 | held |
| 428-17 | The check has no group filter, so a table of several groups widens this. | the predicate; round 2 ran a cluster kept by spawning in another group | held |
| 428-18 | The `999` placeholder codes sort above too. | run again: TRUE | held |
| 428-19 | - In one stored build of link's default run, only LFRA had spawning on such a river, for bull t ... | round 2: every species table of a stored default build, 19 of 19; not read again here | held |
| 428-20 | The ordinary check, `FWA_Upstream()` from the segment itself, already finds spawning above all ... | round 2: every species table of a stored default build, 19 of 19; not read again here | held |
| 428-21 | Proposed | heading | held |
| 428-22 | - [ ] Decide first: this step is part of the clustering rule fresh follows for parity with bcfi ... | round 3: the same expression and distance in the five queries | held |
| 428-23 | Its queries for bull trout, chinook, coho, steelhead and westslope cutthroat hold it, each read ... | round 3: file and line of each | held |
| 428-24 | its sockeye query does not hold it. fresh's check has no group filter, and ... | round 3 for the query; the csv has `cluster_rearing` TRUE for SK; the predicate names no group | held |
| 428-25 | Guard it in fresh, or keep the rule as it is and say so in the help and in ... | agrees with BL-30 and BL-48; under either answer the research file is right | held |
| 428-26 | - [ ] If guarded: try the parent stream only where the cluster's code has more than one label ( ... | put into a scratch copy: the statement takes it, and `100.300000` keeps its parent step (round 3) | held |
| 428-27 | One edit in `.frs_cluster_up_pred()` reaches both directions; | one definition, four uses | held |
| 428-28 | the downstream check is another statement. | `.frs_cluster_both()` phase 3 and `.frs_cluster_downstream()` write their own | held |
| 428-29 | - [ ] A test for the first row of the table, in both directions. | no test pins the first row today: with the guard in, no test file run in rounds 2 to 4 fails but the frozen statements | held |
| 428-30 | - [ ] The statement is one frozen in `test-sql_baseline_323.R`; | with the guard: 5 comparisons fail there. The other frozen record of clustering, the flags in `test-habitat_extent_322.R`, stays green (24 of 24) | held |
| 428-31 | say why it changes. | an instruction; it covers the header lines of the script and test that date the freeze | held |
| 428-32 | - [ ] If guarded: correct each text that describes the unguarded step, or that says fresh runs ... | enumeration B: every place a guard makes false is reached | held |
| 428-33 | No test fails to name them, so search when the guard is written: ... | rounds 2 and 3 ran the test files with the guard; the search was run as written: 158 lines outside `planning/` | held |
| 428-34 | On 2026-12-30 these were among them: the help of `frs_cluster()` and of `frs_habitat_connect()` ... | each named place read: all are members in enumeration B, and the search finds each | held |
| 428-35 | `research/fwa_upstream_predicate.md` and `research/bcfishpass_known_habitat.md`; | each named place read: all are members in enumeration B, and the search finds each | held |
| 428-36 | the header of `data-raw/parameters_fresh.R`; | each named place read: all are members in enumeration B, and the search finds each | held |
| 428-37 | comments in `test-frs_connectivity_wsg.R` and `test-frs_cluster.R`. | each named place read: all are members in enumeration B, and the search finds each | held |
| 428-38 | - [ ] link's suite before and after, and one LFRA run compared: `frs_habitat_connect()`, which ... | `R/frs_habitat.R:1204-1219`; `CLAUDE.md` for link's call | held |
| 428-39 | Not covered: on a side line whose code has several labels, the step tries the river's parent an ... | `subpath(wscode, 0, -1)` drops one label, whatever line it joins | held |
| 428-40 | Found by the backlog sweep #427 while reading #423, which corrects the research file. | #423, #427 | held |

#### #423, added section

| # | sentence | source | verdict |
|---|---|---|---|
| 423-1 | Added by the backlog sweep of 2026-12-30 | heading | held |
| 423-2 | This is move 23 of `planning/backlog.md`; | the Moves row and batch 29 | held |
| 423-3 | batch 29 there is the plan's source. | the Moves row and batch 29 | held |
| 423-4 | - The third task's question is answered: a one-label code within 10 m of a mouth does occur in ... | counted again | held |
| 423-5 | The file's sentence that it is met "in a synthetic fixture rather than in production" is wrong ... | the research file; the count | held |
| 423-6 | - In 7 of those groups the confluence step of `frs_cluster()` can reach another river. | counted again | held |
| 423-7 | 428 is where fresh decides whether to guard it; | #428, first task | held |
| 423-8 | this issue corrects the file only. | of the two issues, only #428 can change the check. Batch 29, named two lines up as the plan's source, also corrects a note and a comment | held, read as "no change to the check" |
| 423-9 | - None of the 144 `.bkt_seg()` calls in the tests puts two blue lines on one code. | parsed in rounds 1 and 3 | held |
| 423-10 | Fixtures built another way are still to be read. | BL-41 | held |

The live body of #428 and its copy in `task_plan.md` differ in no line, and nor do the added section of #423 and its copy, with #428 for `#<new>`. `backlog_edits.py` on `origin/main`'s copy gives the committed file byte for byte, and its second run exits 1.

### B. The places: 25

Three nets over every tracked file outside `planning/`: #428's own search (158 lines); every line that names clustering, connectivity or known habitat within a line of upstream, spawning, bcfishpass, parity, tributary, parent stream, joins, 10 m, mouth or a code (479 lines, 42 files); and every paragraph, read as one string so a line break hides nothing, that puts bcfishpass or parity beside clustering, or a cluster beside upstream, parent or tributary (160 paragraphs, 52 of them holding a word of #428's search). The second and third leave out plan files in JSON, images and data files, and the shared conventions part of `CLAUDE.md`. Two more searches, for other wordings of the step ("boost", "sorts above", "unrelated river", "one-label", "receiving stream") and for bcfishpass or parity alone, added no place. A hit that only calls the function, or is about another trace, is not a row.

| # | place | what it says | false under the guard? | reached by #428's fourth or fifth task? |
|---|---|---|---|---|
| 1 | `frs_cluster()` help, `confluence_m`: `R/frs_cluster.R:48-51`, `man/frs_cluster.Rd:70-73` | the step | yes: a one-label code no longer tries a parent | both: `confluence`; listed |
| 2 | `.frs_cluster_upstream()` block: `R/frs_cluster.R:267-269` | the step | yes | search: `subpath`, `confluence` |
| 3 | `.frs_cluster_up_pred()` block: `R/frs_cluster.R:736-740` | the step | yes | search: `confluence`; the guard edits the function under it |
| 4 | phase-1 comment: `R/frs_cluster.R:565-572` | the step ("confluence-boost zone") and a match to bcfishpass | no: the match it claims is that on-spawning segments stay in clusters | search: `confluence` |
| 5 | phase-2 note `R/frs_cluster.R:512-513`; `direction`, `bridge_gradient` and `connect_extra_upstream` help `:38-45`, `:62-65`, and the Rd | the check, not the step | no: "spawning exists upstream" stays true | not reached, not needed |
| 6 | `frs_habitat_connect()` help: `R/frs_habitat.R:1060-1073`, `man/frs_habitat_connect.Rd:102-123` | the check as bcfishpass's block; "Three differences no argument removes" | yes: a fourth difference | both; listed |
| 7 | `frs_habitat_connect()` example: `R/frs_habitat.R:1133-1139` and the Rd | which species and checks bcfishpass reads known spawning in | no: about the trigger | not reached, not needed |
| 8 | `cluster_confluence_m` defaults: `R/frs_habitat.R:1085-1090`, the Rd, `inst/extdata/parameters_fresh.csv` | the distance only | no | search: `confluence` |
| 9 | `research/fwa_upstream_predicate.md:58-82` | the step and what a one-label code does in it | yes, in every paragraph | both; listed |
| 10 | `research/fwa_upstream_predicate.md:49-52` | the check finds a lone on-spawning segment invalid | no | same file, listed |
| 11 | `research/README.md:12` | `subpath()` on a one-label code | no: true of `subpath()`; move 23 rewrites the row | search: `subpath` |
| 12 | `research/bcfishpass_known_habitat.md:67-69` | the check as bcfishpass's middle row; "Three differences" | yes: a fourth | both; listed |
| 13 | `research/bcfishpass_known_habitat.md:75` | bcfishpass's own 10 m check | no: it says what bcfishpass does | search: `confluence` |
| 14 | `data-raw/parameters_fresh.R:19-27` | clusters run "as their `load_habitat_linear_<sp>.sql` runs them" | yes | both; listed |
| 15 | `tests/testthat/test-frs_connectivity_wsg.R:106-109` | the step on a one-label code | yes | both; listed |
| 16 | `tests/testthat/test-frs_connectivity_wsg.R:404-405` | why the fixture has two labels | yes: the reason goes | both; listed |
| 17 | `tests/testthat/test-frs_cluster.R:241-242` | why minima sit at 1,000 m | yes: the reason goes | both; listed |
| 18 | `tests/testthat/test-frs_cluster.R:94`, `:152-173` | assert the SQL holds `subpath` | no: it still does | search: `subpath` |
| 19 | `tests/testthat/test-frs_params.R:1351-1365` | the bundled csv follows bcfishpass | no: about the csv's values | search: `load_habitat_linear` |
| 20 | `test-sql_baseline_323.R:1-4`, its helper `:1-6`, `data-raw/sql_baseline_323.R:1-14` | the statements are those of the code before #323 | yes, once the record is made again | the fourth task names the test, and the test fails |
| 21 | `CLAUDE.md:56`, `:100-102`; `README.md:92` | name `frs_cluster()` | no | not reached, not needed |
| 22 | `vignettes/fwa-network-query.Rmd:161`, `vignettes/subbasin-query.Rmd:51-53` | bcfishpass is what fresh's classification is "compared against" | no: a comparison, not a match | not reached, not needed |
| 23 | `R/frs_order_child.R:52-54` and its Rd | bcfishpass's exception rows pass its connectivity test, this function tests none | no | not reached, not needed |
| 24 | `NEWS.md`, the entries on #186, #219, #189 and the first `frs_cluster()` | the step, and "what bcfishpass's habitat SQL does" | released history | not a finding, as the brief says |
| 25 | `data-raw/logs/`, `dev/mutation_sweep_sites_*.csv` | records of runs, and match strings on other lines of the file | no: the sites name `.frs_key_match()` and `seg` lines, not the step | search, for the logs |

11 of the 25 are false under a guard, and the fourth or fifth task reaches all 11. A decision to keep the rule makes none false: the two texts that would then say too little, the help and the research file, are named in the first task. The five places no task reaches (5, 7, 21, 22 and 23) are true under either answer.

No credential, host name or home path was found in the added text.

## Clean

No issues found.
