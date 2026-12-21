# Code-check round 3: backlog sweep (#385), branch diff `origin/main...HEAD`

## Checklist read

- code-check-infra.md: in full (no section applies: the diff holds no IaC, compose, cloud-init or SQL it runs).
- code-check.md: the prose of all 14 H3s under `## Mechanisms`, with table rows and evidence blocks skipped. 0 other headings read: the diff holds no code and no security, spreadsheet or PDF material.
- code-check-shell.md: 3 headings read ("`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`", "A list read page by page repeats an item when the list grows between pages"), because of progress.md's Resume block and the open-issue list fed to `unplaced`. The other headings were not read: the diff holds no shell code.
- code-check-r.md: 0 headings read (no R in the diff). All not read.
- code-check-spatial.md: 0 headings read (no spatial code). All not read.
- index, diff and changed files read from file.

## What was checked

- Parser, read-only verbs on the checkout's `planning/backlog.md`. `list`, `free`, `next`, `lanes` and `prwaits` all return rc 0, with no `REFUSE`, `WARN` or `UNKNOWN`. `free` lists moves 5, 8, 12 and 14. `lanes` prints `ordered 10 waits on 5` for the 5-10 pair, and every other pair is `UNORDERED` or `FREE`.
- `unplaced` over today's 28 open issues (paginated, deduplicated) prints only #385. `unplaced` over the base file at 56b8f9b7, fed findings.md's frozen set of 29, prints #382, #384 and #385. The frozen set and today's open list differ only by #382, which is closed and sits only under `## Closed and transferred`.
- The live bodies of #355, #357 and #370 are byte-equal to the three drafts (trailing newline aside). Each body's Touches line equals its batch's line in the file.
- Every Touches path exists on HEAD, except those marked "a new", which are absent.

## Findings

- **[severity: fragile]** planning/backlog.md:198 (batch 16 prose, a line this pass rewrote), planning/active/umbrella_370.md:1, :9, :15 and :18, and #370's live body. The text says link reaches **four** fresh internals through `getFromNamespace()`, `.frs_run_connectivity()` among them, and that link's "four call sites in `R/` were read at link's `origin/main` and match `tests/testthat/link_internals.R`". That is false today.
  - link's `.lnk_fresh_required_internal_formals()` (`R/lnk_preflight_fresh.R`, link `origin/main`) lists three: `.frs_habitat_models`, `.frs_near_river_specs` and `.frs_sql_num`. Its comment there says `lnk_pipeline_connect()` "reached a fourth, .frs_run_connectivity, until it called the exported frs_habitat_connect() of fresh 0.59.0".
  - A search of link's `R/` for `getFromNamespace(` finds exactly three call sites: `lnk_config.R:428`, `lnk_discharge.R:506` and `lnk_persist_write.R:377`.
  - The change is link commit b81c98c4b, which reached link's `main` in link PR #599 on 2026-12-11. So the sentence was true when the 2026-12-05 pass wrote it, and false at the 12-13, 12-14 and 12-20 passes that carried it.
  - fresh's own CI already reports the gap. The `link-tests` run of 2026-12-20 (run 50611813039, PR #383) logs `internals: differ; link only: ; fresh only: .frs_run_connectivity(...)` on both base and PR. `.github/scripts/link_tests.R` reports a difference both sides share and does not fail on it.
  - Why it matters: move 14's gate ("which of the four become exports"), its Done-when ("each of the four is exported, has an exported `frs_` equivalent, or is named for link to copy") and its Order row (backlog.md:68) all ask the owner to decide on an export link no longer calls, and to file a link issue for an internal link already dropped. What the build plausibly needs for that one is to remove `.frs_run_connectivity` from `tests/testthat/link_internals.R`, which the plan does not mention.
  - What then stays on move 14's Touches line is the gate's call and is not measured here: `R/frs_habitat.R` and `man/frs_habitat_connect.Rd` are listed only for `.frs_run_connectivity()`.
  - The same sentence sits outside this diff in #365's own body ("link calls four fresh internals") and in `CLAUDE.md:100` ("`.frs_run_connectivity()`, whose seven formals link pins").
  - This is not one of the round-1/round-2 sentences (the `range_mode` note). It is a further instance of their mechanism, below.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "Written data outlives the fix"

## Mechanism

**The pass verified only what it wrote, and inherited the rest.** Each paragraph the pass touched was rewritten around one new sentence (a waits sentence, the #384 text). Every other sentence in it was carried over, as were the whole umbrella bodies republished through `gh issue edit`. All of it went out under the new `**Verified:** 2026-12-20` line. The carried prose came from two ancestors, neither of them re-read against the artifact it describes:

1. **Earlier passes' prose:**
   - Round 1: link's `range_mode` work "open", written by the 2026-12-13 pass and stale since link#573 closed.
   - This round: link's "four call sites", written by the 2026-12-05 pass and stale since link PR #599.
2. **A reviewer's prose:** round 2's "so a wider #351 test changes the overlay rows a link run gets", adopted from round 1's own finding text without being run.

The shared assumption is that a sentence already in the file, or handed over by a reviewer, is a measurement. The most exposed sentences are present-tense claims about another repo's state (link, fwapg), because that state moves without any commit to fresh.

Where it reaches: every present-tense claim about an external system in a paragraph this pass rewrote, or in a body it republished. Each was checked:

| place | claim | verdict |
|---|---|---|
| backlog.md:198; umbrella_370.md:1, :9 (#370 live) | link reaches four internals; its four call sites match `link_internals.R` | **FALSE** (finding above) |
| backlog.md:68, :198; umbrella_370.md:15, :18 | the gate and Done-when over "the four" | rest on the false premise |
| backlog.md:198; umbrella_370.md:20 | no link open issue or PR names this work (search `getFromNamespace`, `fresh internals`) | TRUE in substance. The `fresh internals` search now returns link PR #652 (opened 2026-12-20), whose only match is "The pinned internals' formals are unchanged". It names no export work |
| backlog.md:158 (removed); umbrella_355 (removed) | link's `range_mode` work open / consequence for #351 | cut in rounds 1-2. Both are gone from the file and from #355's live body (checked) |
| backlog.md:158; umbrella_355.md:15 | SK and KO each carry two connected spawn rules with one target and distance, in rules link also ships | TRUE (`yaml::read_yaml`: SK and KO both have 2 rules, `rearing`, 3000) |
| backlog.md:158; umbrella_355.md:17 | no link code calls `frs_habitat_species()` | TRUE (code search of link: no `R/` hit) |
| backlog.md:158 | the plans for #382 are on link's open branch | TRUE (`644-backlog-move-45-...`, link PR #652 open; seven `*_a_spawn_upstream.txt` files) |
| backlog.md:174 | bcfishobs has had no Makefile since October 2024 | TRUE (contents API 404; last Makefile commit 2024-10-17) |
| umbrella_357.md:18 | fwapg's `fwa_indexpoint()` follow-up is open | TRUE (fwapg#41 open) |
| backlog.md:17 | the fwapg fix and decision move 13 and #265 wait on are open | TRUE (fwapg#60, fwapg#36 open) |
| backlog.md:190; umbrella_355 batch 15 (not rewritten) | link calls classify with no `wsg_code` | TRUE (`R/lnk_pipeline_classify.R:121`) |
| CLAUDE.md:100 (outside diff) | `.frs_run_connectivity()`'s formals are pinned by link | FALSE, same cause. Not in this diff |
| #365 body (outside diff) | link calls four internals | FALSE, same cause. Not in this diff |

## Enumeration

Population: the 15 lines of `claims_backlog.txt` and the ADDED/REMOVED lines of the three `claims_umbrella_*.txt` files, split into sentences: **88 sentences**. A REMOVED sentence is judged on whether its removal was correct (TRUE = right to remove, or replaced correctly). N/A marks a rule, a plan, a gate, a heading fragment or parser grammar, which states no fact.

**Totals: TRUE 66 · FALSE 1 · UNMEASURED 0 · N/A 21.**

| # | sentence (abridged) | verdict | evidence |
|---|---|---|---|
| S001 | Verified 2026-12-20, 29 open, unplaced #382 #384, 56b8f9b7 (v0.61.2), PR #383's branch, plans on link's branch, fwapg both open, Plan review, #383 merged closing #382, #385 | TRUE | `unplaced` on base file with the frozen set: #382 #384 #385. `git show 56b8f9b7:DESCRIPTION`: 0.61.2. Link branch listing. fwapg#60/#36 open. `review-plan.md` exists. PR #383 MERGED 2026-12-20T15:39:15Z, closing [382]. #385 title |
| S002 | move 8 waits on 1, 3 | TRUE | `list`: 1 and 3 done. `lanes`: 5-8 and 8-10 share only files |
| S003 | move 10 (7 issues), waits 5, 9 | TRUE | 6 in batch 11 + 1 in batch 15. `lanes`: ordered 10 waits on 5 |
| S004 | move 12 waits on — | TRUE | `lanes`: 12 clashes only on CLAUDE.md |
| S005 | move 14 waits on — | TRUE | `lanes`: shared files only; exports sit beside pinned internals |
| S006 | a shared file is no wait | N/A | rule |
| S007 | moves sharing one may run at once; `waits on` names only real dependencies | N/A | rule |
| S008 | lane A is core habitat code and every CLAUDE.md move; D shares no file with it | TRUE | all open CLAUDE.md movers (5, 8, 10, 12, 14) are lane A. `lanes`: FREE x-13 for every open pair |
| S009 | move 10 alone waits on an open move; move 5's 2nd PR rewrites key, insert, habitat joins | TRUE | `list` waits. #322 Decisions: 2nd PR makes "every read and the unique key match on the extent". `.frs_connected_waterbody()` joins via `.frs_key_match()` |
| S010 | 8, 12, 14 wait on none; until 12-20 for shared files alone | TRUE | 8's cell names only ticked moves (round 2). The old lanes paragraph (52bae2c2) sequenced shared files; 12/14's old reasons named files |
| S011 | move 5's `data-raw/` narrowed 12-03 | TRUE | #322 comment 2026-12-04; Touches names two data-raw files |
| S012 | Order row 11: six members; #384 edits the same arm as #352 | TRUE | both in `.frs_connected_waterbody()` (R/frs_habitat.R:2035) |
| S013 | Order row 16: split from move 9 which pinned the four; needs no other move's code | TRUE | fresh's `link_internals.R` pins four. Exports beside internals |
| S014 | batch 2 Touches (adds frs_habitat.R, frs_cluster.R, frs_order_child.R) | TRUE | the three call `.frs_key_match()` (grep). PR #360 edited all three |
| S015 | batch 11 Touches | TRUE | every path exists; "a new" ones absent |
| S016 | five defects | TRUE | #352 #349 #330 #351 #362. #384 not a defect |
| S017 | #352 first rule decides; arm ignores target | TRUE | issue title. `.frs_connected_waterbody()` reads no target |
| S018 | #349 blank cluster_direction | TRUE | issue title |
| S019 | #330 wide path reads lakes only | TRUE | R/frs_habitat.R `frs_habitat_species()` reads `fwa_lakes_poly` only |
| S020 | #351 docs vs trim | TRUE | issue title |
| S021 | #352 #349 #351 from #323's review, reach link-called code | TRUE | link calls `frs_habitat_connect()`, `frs_habitat_overlay()` |
| S022 | baseline's connectivity record runs CO and BT only | TRUE | `readRDS(sql_baseline_323.rds)$run_connectivity`: species CO, BT only |
| S023 | no test calls `frs_habitat_species()` | TRUE | grep tests/: one comment only |
| S024 | #362 wide path tests channel width, no floor (at 777c0f7) | TRUE | still so on HEAD. Its frs_habitat() half is dated, and S038 supersedes it |
| S025 | 13.3 km to 37.4 km | TRUE | planning/archive/2026-12-issue-356-vignettes-own-outputs/findings.md. S038 dates it |
| S026 | one change closes both | N/A | plan |
| S027 | gate #352 (SK/KO two rules, same target) … | TRUE | yaml: SK and KO each 2 rules, `rearing`, 3000 |
| S028 | vignette and script read the CSV for access_gradient_max alone | TRUE | grep habitat-pipeline.Rmd, vignette_habitat_pipeline.R |
| S029 | waits on move 5 (key, insert, joins) and 9 | TRUE | as S009 |
| S030 | #384 from #383's review; inlined `EXISTS`; runs per row when outer estimated at 1 | TRUE | #384 body. R/frs_habitat.R:2103-2124. All seven plans show the outer side estimated at rows=1 |
| S031 | 713-1,408 runs, 0.8-1.2 ms, 0.7-1.7 s; index lookup then habitat scan | TRUE | seven plans: loops 713…1408, 0.806…1.227 ms, 657…1739 ms. Bitmap on streams GiST, hash probe of habitat |
| S032 | MATERIALIZED reads rearing set without those indexes, stops at first match | TRUE | PostgreSQL semantics: a CTE Scan carries no index (CTE Scan nodes in link's `*_materialized_explain_analyze.txt`). A semi-join stops at first match (rows=1 per loop) |
| S033 | not timed | TRUE | link's only materialized plan materializes `valid_clusters`, not `rearing_segs` |
| S034 | text shared by both `lake_adjacent` settings; reaches sockeye under `default` | TRUE | one `rearing_spawn_ctes` (R/frs_habitat.R:2162, :2168). `babl_default_sk` plan exists |
| S035 | after #352's choice, from a main with #383 | N/A | plan (main holds #383: TRUE) |
| S036 | Done when for #384 | N/A | plan |
| S037 | Members add #384 | N/A | parser grammar (round 2 checked) |
| S038 | PR #348 brought link's rules 12-13; CO L rule no floor, 10 km | TRUE | PR #348 merged 2026-12-13T02:56Z. yaml CO L rule: no `lake_ha_min`, `requires_connected: spawning`, 10000 |
| S039 | load.sh runs make all; bcfishobs no Makefile since Oct 2024 | TRUE | docker/load.sh:150. bcfishobs contents 404; last Makefile commit 2024-10-17 |
| S040 | gate folds two; CLAUDE.md example names a migration carrying the second only | TRUE | #336 body |
| S041 | one scratch fwapg verifies both | N/A | plan |
| S042 | second instance exports its project and image | TRUE | docker/README.md "A second instance" |
| S043 | without project/image, recreate or old pin | TRUE | same section |
| S044 | gate #336/#334 | N/A | gate |
| S045 | waits on no move; shares only CLAUDE.md with 5, 8, 10, 14 | TRUE | `lanes` |
| S046 | batch 16 Touches | TRUE | paths exist; "a new" ones absent |
| S047 | link reaches four internals; four call sites match `link_internals.R` | **FALSE** | link has three (`.lnk_fresh_required_internal_formals()`; three `getFromNamespace(` sites). fresh's link-tests log: "fresh only: .frs_run_connectivity" |
| S048 | move 9 pinned them with a contract test and the workflow | TRUE | `link_internals.R`, `test-link_contract.R`, link-tests.yaml |
| S049 | `.frs_run_connectivity()` has an exported counterpart | TRUE | NAMESPACE: `export(frs_habitat_connect)` |
| S050 | each export beside its internal, so the test and workflow keep passing | TRUE | by construction: the test reads the internals' formals |
| S051 | `link_tests.R` compares entry by entry with link's list | TRUE | `.github/scripts/link_tests.R:143-144` setdiff both ways |
| S052 | the build files link's issue and a retirement issue | N/A | plan |
| S053 | no link open issue/PR names this work | TRUE | `getFromNamespace` search: 0. `fresh internals`: link PR #652, which names no export work |
| S054 | `man/` names follow the gate | N/A | plan |
| S055 | Done when: each of the four … | N/A | plan; rests on S047 |
| S056 | Gate: which of the four … | N/A | gate; rests on S047 |
| S057 | waits on no move; shares files with 5, 8, 10, 12 | TRUE | `lanes` |
| S058 | not a defect | TRUE | #365 asks for an API, reports no fault |
| S059 | #382 closed by PR #383 on merge 12-20 | TRUE | #382 closed 15:39:16Z; PR closing refs [382] |
| S060 | REM old batch 11 Touches | TRUE | replaced by S063 |
| S061 | #384 from PR #383's review, in the arm #352 may change | TRUE | as S030 |
| S062 | once per spawning segment, about 1 ms, index lookup | TRUE | as S031 |
| S063 | new batch 11 Touches | TRUE | equals backlog.md:156 |
| S064 | REM "In flight elsewhere:" | N/A | fragment |
| S065 | REM link opting into range rules | TRUE | right to remove: link#573 closed. Search returns 0 |
| S066 | REM waits on move 5 (files) and 9 | TRUE | replaced by S074 |
| S067 | REM 8 and 12 wait on this one | TRUE | right to remove: they share only CLAUDE.md |
| S068 | "Not a gate, settled in the build:" | N/A | heading |
| S069 | "#384." | N/A | fragment |
| S070 | MATERIALIZED without indexes; not timed | TRUE | as S032, S033 |
| S071 | time both texts … (the two settings share the text) | N/A | plan (shared text: TRUE) |
| S072 | present text stays unless … | N/A | plan |
| S073 | after #352's choice, from main with #383 | N/A | plan |
| S074 | waits on move 5 (#322) … and move 9 | TRUE | as S009 |
| S075 | 8, 12, 14 do not wait on this one | TRUE | `lanes` |
| S076 | #384 title row | TRUE | matches the live title |
| S077 | REM 12 waits on 5, 8, 10 | TRUE | right to remove: CLAUDE.md only |
| S078 | "Waits on no move:" | N/A | fragment of S079 |
| S079 | shares only CLAUDE.md with 5, 8, 10, 14 | TRUE | `lanes` |
| S080 | REM old batch 16 Touches | TRUE | replaced by S081 |
| S081 | new batch 16 Touches | TRUE | equals backlog.md:196 plus the `man/` note |
| S082 | REM "Waits on moves 5, 8, 10, 12:" | N/A | fragment |
| S083 | REM file reasons | TRUE | right to remove: shared files are no wait |
| S084 | REM "runs after each" | TRUE | replaced by S088 |
| S085 | "Waits on no move:" | N/A | fragment of S086 |
| S086 | shares files with 5, 8, 10, 12 | TRUE | `lanes` |
| S087 | needs none of their code | TRUE | exports sit beside pinned internals |
| S088 | not a defect, ranks below each | TRUE | as S058 |

## Checked, not flagged

- The batch 16 search parenthetical (`fresh internals`) now returns link PR #652. Its one match ("The pinned internals' formals are unchanged") is not the export work, so the sentence holds.
- PR #360 also edited `R/frs_feature_index.R`, which batch 2's Touches line does not name. No other open move names that file, so no clash is hidden.
- Not re-flagged, as briefed: the #322 body / batch 2 Touches gap; "this Mac" wording; findings.md:36 and :38; the backlog_edits.patch Singles placement; "PR #383 is open" in the plan files.
- A scratch file was briefly written to `/tmp`, outside the mktemp directory, and deleted in the same command; nothing in the repo or on GitHub was touched.

planning/active/review-round3.md
