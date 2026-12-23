# Code review, round 3 (planning/backlog.md)

## Checklist read

- `code-check-infra.md`: in full.
- `code-check.md`: the prose of all 14 H3 sections under `## Mechanisms` (their `|` table rows skipped), and "Documentation Staleness". The other 24 H3 sections not read.
- `code-check-r.md` (137 sections), `code-check-shell.md` (77), `code-check-spatial.md` (101): index headings only, none of their sections read. The assigned text has no R, shell or spatial code.
- index, diff and changed files read from file. The index was read by heading; the diff file's `planning/backlog.md` part is identical to `git diff origin/main...HEAD` at 9d2f7df2.

## Enumeration

**Mechanism.** Each earlier finding is a sentence that restates a source (a README, an issue, a set of files) with a wider or older scope than the reading behind it: a missing "fresh", a missing "only for a second instance", "one each" for a set whose members differ, or a statement about an issue body that this same branch then edited. The reading was right and the quantifier was added in the writing, so checking the cited fact passes and the sentence is still wrong. A fix written from the finding, not from the members of the set, repeats it (round 1's parenthetical). The set it reaches is every sentence that says who does something, how many do, or what a document says.

**Set.** The added lines of `planning/backlog.md` were split by script: each sentence, each table cell, and each clause of the Verified paragraph is one unit. Size: 106. Verdicts: 77 TRUE, 0 FALSE, 29 NOT A CLAIM. "main" is `origin/main` at 6081735f, whose only commit after e7efe4a9 is a `CLAUDE.md` sync.

Verified paragraph (line 19)

1. TRUE. 36 issues are open now; without #398 and #399, filed on 2026-12-23, 34. The frozen set in findings.md also has 34.
2. TRUE. All seven are open. e7efe4a9's DESCRIPTION says 0.61.3. `unplaced` over the open issues, on a copy of the file, prints #396 and #399 alone, so the seven are now placed.
3. TRUE. #395 is move 8's pull request and #388 move 14's, both open. Move 12 had only a branch then; #397 was opened at 20:11 UTC that day.
4. TRUE. Re-parsed: see 69.
5. TRUE. Re-read: see 60 to 62.
6. TRUE. The search still returns scripts in other repos.
7. TRUE. fwapg#60 (named by #304) and fwapg#36 (named by #265) are both open.
8. TRUE. review-plan.md holds the review.
9. TRUE. #396 is "Backlog sweep 2026-12-22".

Moves rows (lines 46, 47)

10. NOT A CLAIM.
11. TRUE. #398 is titled "Backlog move 17".
12. TRUE. #390, #394 and #389 make three.
13. TRUE. `list` reads it as open; its one wait is a move, which is the file's form.
14. TRUE. Batch 19 lists `CLAUDE.md`.
15. TRUE. See 71.
16. NOT A CLAIM.
17. NOT A CLAIM.
18. TRUE. #387 is the issue that retires the internals.
19. TRUE. One member.
20. TRUE. #387 waits on link's move to the exports, "merged and released, with its list of fresh internals empty", and names the link issue, which is open.
21. TRUE. Batch 21 lists `CLAUDE.md`.
22. TRUE. See 99.
23. NOT A CLAIM.

Lanes and Tracks (lines 49, 51)

24. NOT A CLAIM (a rule).
25. NOT A CLAIM (a rule).
26. TRUE. Move 13 is the only open lane D move; `lanes` prints FREE for it against each of moves 5, 8, 10, 12, 14, 17 and 18, batch 20's `docker/` files included.
27. TRUE. Of the eight open moves, 10 (on 5), 17 (on 12) and 18 (on 14) name an unticked move. 5 and 8 name only ticked ones; 12, 13 and 14 name none.
28. TRUE. #322's second pull request puts both route measures on the rows and changes the key and every read; batches 15 and 11 edit the insert and those joins.
29. TRUE. #397's `load.sh` runs bcfishobs's `process.sql`, then stops if `bcfishobs.observations` is empty.
30. TRUE. See 93 and 99.
31. TRUE. No open move in their `waits on` cells. The clause on 2026-12-20 is main's own sentence, unchanged.
32. TRUE. Main's own sentence, unchanged; batch 2's Touches names the two scripts.
33. TRUE. Open issues by label: #65, #167, #275; #288; #391, #392, #393. #257's closing comment gives the split.

Order rows (lines 75 to 77)

34. NOT A CLAIM.
35. TRUE.
36. TRUE. Agrees with the batch's members.
37. TRUE.
38. NOT A CLAIM.
39. NOT A CLAIM.
40. TRUE. #390: `R/frs_break.R` lines 453 and 459, the test file's lines 421 and 439. #394: the `classes` help and a test of the refusal.
41. NOT A CLAIM.
42. TRUE.
43. TRUE.
44. TRUE.
45. NOT A CLAIM (the gate's options; they match #389's).
46. NOT A CLAIM.
47. TRUE. See 80.
48. NOT A CLAIM.
49. TRUE.
50. TRUE.
51. TRUE.
52. NOT A CLAIM.
53. NOT A CLAIM.
54. TRUE. #387 opens "Split from move 14".

Batch 19 (lines 223 to 229)

55. NOT A CLAIM.
56. NOT A CLAIM.
57. TRUE. #398 carries it.
58. TRUE. All 14 paths exist on main, and every file there that names the old view is in the list but the design record under `inst/issues/`, which findings.md notes.
59. TRUE. The script's `tbl_obs`, the vignette's second call, one example of `frs_feature_find()` and two of `frs_break_validate()`. bcfishobs's `process.sql` inserts into `bcfishobs.observations` and into no `events` table.
60. TRUE. Re-read today, read-only: 0 and 375,962.
61. TRUE. The entry has ten columns and all ten are in the table. `bcfishobs.observations` matches no earlier pattern in the function.
62. TRUE. Run read-only on a copy of main's code: a specification with the two names returns 172 rows for the vignette's area, and the bare table name fails on `wscode_ltree`. The old view returns 0 rows.
63. TRUE. The validate examples filter on `species_code` and `observation_date`, both in the table. The primary key is `observation_key`. `frs_feature_find()` writes `feature_id`; the index example names `fish_observation_point_id` today, so this is a change to make.
64. TRUE. The id is the entry's first column, and the rows `vignette_rows_sort()` returned were in its order.
65. TRUE, as scoped to fresh. The names of every tracked `.rds`, `.csv` and `.gpkg` outside the logs were read: only `subbasin_data.rds` holds either id, as a column nothing joins on. Move 12's comparison lost 1,769 `observation_key` values between editions; #390 calls the other id unstable.
66. TRUE. Batch 18's section records the owner's choice. The rest is an instruction. The bundle holds 117 observations against 172 now, so there is a change to describe.
67. TRUE. The help says `threshold` is ignored. With both given, the statement recorded holds `gradient > 0.05` and no class.
68. TRUE. #394's first option, marked suggested.
69. TRUE. Parsed on main, on the three open branches and in link: no call names both or passes either by position. The example text was scanned as well, with no hit. link has three calls, each with `classes` alone.
70. TRUE. On #395's branch the test compares six recorded calls, each with one of the two arguments, with statements frozen before that change.
71. TRUE. See 29. #394 touches no observation.
72. NOT A CLAIM (acceptance).
73. NOT A CLAIM.
74. TRUE.

Batch 20 (lines 231 to 237)

75. NOT A CLAIM.
76. NOT A CLAIM.
77. TRUE.
78. TRUE. The first two exist; the third is marked new and does not.
79. TRUE. `docker compose config` in two scratch directories, each with a `docker/` holding main's file: both give project `docker`, container `fresh-db`, port 5432.
80. TRUE. The same run gives the default image and a data directory under each copy. The project and container are the first checkout's, by name.
81. TRUE. README line 96 has the exports and the parenthetical. `worktree` appears nowhere under `docker/` on main or on #397's branch, and `checkout` there only means fwapg's. `docker/.env` is ignored by `docker/.gitignore`, and this worktree has none.
82. NOT A CLAIM (the gate).
83. TRUE. `name: fresh-${PWD##*/}` is refused as an invalid interpolation, and `${PWD}` puts the whole path in the name.
84. TRUE. link's `data-raw/` scripts, logs left out: two run it in commands, two set it as a default, one has it in a message, one in a comment. One test file pins it. Scripts in other repos hold it (see 6).
85. TRUE. `config` renders the file and starts nothing.
86. NOT A CLAIM (acceptance).
87. NOT A CLAIM.
88. TRUE.

Batch 21 (lines 239 to 245)

89. NOT A CLAIM.
90. NOT A CLAIM.
91. TRUE. #387 is its own umbrella.
92. TRUE. Twelve of the 13 paths exist on main; the one marked new is on #388's branch.
93. TRUE. #388 exports `frs_habitat_models()`, `frs_near_river_specs()` and `frs_sql_num()`. link's `R/` has three `getFromNamespace()` calls on fresh, one for each internal.
94. TRUE. The list has two readers, `test-link_contract.R` and `link_tests.R`, whose comparison the workflow runs.
95. TRUE. #387 says so.
96. TRUE. The Moves row's umbrella is #387.
97. TRUE. Calls on main: `frs_habitat_classify.R` 252 and 280; `test-utils.R` and `rear_wetland_floor_check.R` line 76 the first; `test-near_river_inherit.R` and `test-near_river_rules.R` the second. No other file calls either but the contract test, which goes.
98. TRUE, given its second half. `.frs_sql_num()` is in 11 files under `R/`; #388's export refuses a vector and a missing value, which `test-utils.R` pins the internal as answering. See "Noted, not raised".
99. TRUE. `test-link_exports.R` is on #388's branch and not on main. link's preflight refuses a fresh that lacks an internal it lists.
100. NOT A CLAIM (acceptance).
101. NOT A CLAIM.
102. TRUE.

Tracks and closed entry (lines 247, 249, 275)

103. NOT A CLAIM.
104. TRUE. The label holds those three, all open.
105. TRUE. #391 wants "the finders' statements pinned unchanged by the baseline move 8 froze", which is on #395's branch and not on main.
106. TRUE. Closed 2026-12-22 at 16:10 UTC with a comment naming the three.

**Noted, not raised.** In 98, "those five change only if one of the two folds" leaves out one case: `test-utils.R` and `rear_wetland_floor_check.R` also call `.frs_sql_num()`, so they would change if that one folded. The sentence goes on to say it probably stays, and a build that folded it would have to list its callers across `R/` anyway, so no work goes wrong.

**Reworded text.** The four earlier fixes inside this file (batch 20's sentence and first option, and batch 19's and 21's sentences: units 61, 65, 81, 82, 97) were each measured again, and all hold.

**Not checked.** Whether the database behind `LAYERS_PG*` can be reached, and any `up`, `run` or `down`. The process claims in 2 to 8 were checked against their results and the planning records, not by watching them happen.

**Private text.** The added lines were searched for hosts, addresses, credentials, home paths and private repository names. Nothing found.

## Clean
No issues found.
