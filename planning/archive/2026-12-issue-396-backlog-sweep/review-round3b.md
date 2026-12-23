# Code review, round 3b (issue bodies, task_plan.md, progress.md)

## Checklist read

- `code-check-infra.md`: in full.
- `code-check.md`: the prose of every H3 section under `## Mechanisms` (their `|` table rows skipped), and "Documentation Staleness". The other H3 sections not read.
- `code-check-r.md` (137 headings): "A `function(...)` mock hides arguments the real callee no longer accepts" read; the other 136 by index line only.
- `code-check-shell.md` (77) and `code-check-spatial.md` (101): index lines only, no section read. The assigned text has no shell or spatial code.
- index, diff and changed files read from file.

## Enumeration

**Mechanism.** A fact is copied from another record (an issue body, a script's header, an earlier plan) or written on one date, and is not derived again from the artifact it describes. It then holds for the case the writer had in view and fails for the set, or for the artifact as it is now. Rounds 1 and 2 found it in quotes and counts. In this round it is "script X reruns them": the script was checked for being there, not for still working against today's function.

**Set.** Every sentence, table row and clause that states a fact in the assigned text. Size: 87 units: 72 TRUE, 8 FALSE, STALE, INCOMPLETE or in disagreement, 7 NOT A CLAIM. "main" is `origin/main` at 6081735f. #398 and #399 were re-read today: each body equals its file but for the final newline. Docker behaviour was read from the files and from `docker compose config`; nothing was started. Database facts come from read-only counts.

### #398, `umbrella_17.md`

1. Line 1, vignette and help read the filled table: TRUE. `bcfishobs.observations` holds 375,962 rows, the view 0.
2. Line 1, a call giving both ways gets the wrong one: TRUE. The help says `classes` wins; the code takes the `threshold` path.
3. Line 1, a bare command from a second checkout reaches the first's database: TRUE. `docker compose config` in two copies of `docker/` prints the project name `docker` and container `fresh-db` for both.
4. Line 1, `down` removes the container, `run` can start one on another image over an empty data directory: TRUE as read. The data directory is a relative bind mount and the image comes from a gitignored `.env`, so both belong to the checkout.
5. Line 3: NOT A CLAIM (instructions).
6. Line 5: NOT A CLAIM (instructions).
7. Line 7, move 12's loader fills `bcfishobs.observations`: TRUE (PR #397's `docker/README.md`).
8. Line 7, #394 and #389 need nothing from move 12: TRUE. Neither body names it, and `docker/README.md` is the only shared file besides `CLAUDE.md`.
9. Line 7, moves 5, 8, 10, 14 share files and are not waited on: TRUE (`lanes`, on a copy).
10. Line 11, both edit `R/frs_break.R`'s help and its test: TRUE. The old view is named twice in each.
11. Line 11, #390 split from move 12, #394 found reviewing move 8: TRUE (both issue bodies).
12. Line 13, the files: TRUE. Every file on main that names the old view is listed, bar the frozen design record under `inst/`.
13. Line 17, `frs_network()` takes the code columns: TRUE. The table's are `wscode` and `localcode`.
14. Line 17, `frs_break_validate()`'s examples change only the table name: TRUE. The columns they use are all in the table.
15. Line 17, `observation_key` is the primary key: TRUE (catalog).
16. Line 17, `frs_feature_index()`'s example names `feature_id`: TRUE. `frs_feature_find()` writes that column.
17. Line 17, `frs_default_cols()` has a matching entry, and one for the old view: TRUE.
18. Line 18, `fish_observation_point_id` is first and the script sorts by columns in order: TRUE.
19. Line 19, nothing fresh stores is keyed on either id: TRUE. Text reworded twice before; it now holds.
20. Line 20, the layers come from `LAYERS_PG*`, the owner's choice for move 16: TRUE.
21. Line 21, refusing both is the issue's suggestion: TRUE (#394).
22. Line 21, no call in fresh or link gives both: TRUE. Every `frs_break_find()` call was parsed; link's three pass `classes` alone.
23. Line 23: NOT A CLAIM (acceptance).
24. Lines 27 and 28, titles: TRUE.
25. Line 32, found while move 12 was planned; shares `docker/README.md`: TRUE.
26. Line 34, the files: TRUE for both options.
27. Line 38, the README says so only of a second instance started from one directory: TRUE (`docker/README.md:96`). Text reworded in round 1; it now holds.
28. Line 38, a compose file cannot compute a name from its path: TRUE.
29. Line 38, six scripts, four in commands or defaults, one test: TRUE (counted on link's main).
30. Line 38, scripts in other repos use the name: TRUE.
31. Line 40, `config` starts nothing: TRUE.
32. Line 42: NOT A CLAIM (acceptance).
33. Line 46, title: TRUE.

### #399, `research_issue.md`

34. Line 1: TRUE for the three oldest sections; line 3 gives the later dates.
35. Line 3, age alone, 1,748 words, no section named for an issue, 2026-10-21, 62 days: TRUE (the check was rerun).
36. Line 3, the three later dates: TRUE.
37. Line 7, three sections, all dated 2026-10-21: TRUE.
38. Line 7, `near_river_check.R` and the archive's probes made the Bulkley and province-wide counts: FALSE for the province-wide ones. Finding 2.
39. Line 8, whether the function still sends the SQL timed: NOT A CLAIM (a question).
40. Line 8, `network_features_prefilter.R` reruns the timings: FALSE. Finding 1.
41. Line 9, the end-to-end times include reading the arrays into R: TRUE for the array result.
42. Line 9, read without sf since #244, 2026-12-03: TRUE (UTC close date).
43. Line 9, 41 s and 50 s for SETN: TRUE (means of the committed log's runs).
44. Line 9, `network_features_exists.R` reruns them: FALSE as written. Only two of its forms still run, and SETN is not in its default groups. Finding 1.
45. Line 10, GEOS 3.13 in November: TRUE by the commit (2026-11-25) and `docker/README.md`; the merge was in December.
46. Line 10, an existing database stays on the old image (#335): TRUE; #335 is open.
47. Lines 11 and 13: NOT A CLAIM (instructions).

### #389's sentence and #390's bullet

48. #389, what `docker/README.md` says of a second instance: TRUE, and it agrees with #398 line 38 and `planning/backlog.md` batch 20.
49. #390, `frs_default_cols()` has an entry for `observations`: TRUE (`R/frs_network.R`).
50. #390, the table holds every column the entry names: TRUE, all ten. It agrees with task_plan.md line 18.

### `task_plan.md`, lines 9 to 75

51. Line 13, option a in #396's body on 2026-12-23; one more check before the label came off: TRUE.
52. Line 14, moves 8, 12 and 14 in review or being built: TRUE (PRs #395, #397, #388).
53. Line 14, move 13 waits on fwapg; #390 was split from move 12: TRUE.
54. Line 15, #387 waits on a link release and was split from move 14: TRUE.
55. Line 16, the three carry the track's label and its umbrella lists them: TRUE for all three.
56. Line 17, the two waits: TRUE.
57. Line 18: TRUE (49, 50).
58. Line 19, no blocker, 13 findings: TRUE (`review-plan.md`).
59. Line 25, #257 closed 2026-12-22 and split in three: TRUE.
60. Line 29, move 17's lane, wait and reasons: TRUE.
61. Line 30, shared help and test file; 0 and 375,962 rows; no new argument: TRUE.
62. Line 30, "one example also changes its id column": FALSE, two do. Finding 3.
63. Line 30, no call gives both arguments: TRUE (22).
64. Line 31: TRUE, and it agrees with #398 line 38 in all four counts.
65. Lines 32 and 33, move 18 and batch 21: TRUE.
66. Line 35, no existing batch, gate or model changes: TRUE.
67. Line 39, "the keying family's last open member (#300)": FALSE. Finding 3.
68. Line 39, move 10 waits on move 5; freed 2026-12-23: TRUE.
69. Line 40, #349 stops a run, #353 writes rows with no parent segment: TRUE.
70. Line 41, `down` removes the container and the data stays: TRUE (bind mount).
71. Line 43, moves 8 and 14 "open with passing checks", move 12 "is being built": STALE. Finding 3.
72. Line 43, both waits on fwapg are open there: TRUE (fwapg#36, fwapg#60).
73. Line 47, these pairs and no `UNKNOWN`: TRUE, 11 pairs on a copy.
74. Lines 51 to 55, the shared files and marks: TRUE for every row.
75. Line 57, no unordered pair needs the other's code: TRUE.
76. Line 57, what the three branches edit beyond their batches: INCOMPLETE. Finding 3. The files it does name are right, "all four" `man/` files included.
77. Line 57, no `waits on` changes: TRUE; the missing file does not alter it.
78. Line 61, age flagged; no open or closed issue asks for this: TRUE (searched both).
79. Lines 65 to 71, 34 = 18 + 2 + 7 + 6 + 1: TRUE, each member counted.
80. Line 73, none left open by a ticked batch: TRUE.
81. Line 75: NOT A CLAIM (an intention; progress.md line 88 records it done).

### `progress.md`, lines 84 to 91

82. Line 86, no file the plan names had moved: TRUE by `review-plan.md`'s list. Only `CLAUDE.md`'s generated part moved.
83. Line 86, move 12's pull request opened since the park; its README agrees with batch 19: TRUE. Text corrected in round 1; it now holds.
84. Lines 87 and 88: TRUE for the answer, coverage, lanes and models.
85. Line 89, #398 and #399 filed, one line of #390 corrected: TRUE.
86. Line 90, nothing carries #322's second piece: TRUE for branches and pull requests, and #322 has no label. Sessions were not checked.
87. Line 86 against task_plan.md line 43: they DISAGREE on move 12 (pull request open, or being built). Finding 3.

Facts stated in more than one place agree in every copy, `planning/backlog.md` included, except those in Finding 3.

Private text: the assigned text was searched for host names, addresses, credentials, home paths and private repository names. Nothing found.

## Findings

- **[severity: bug]** planning/active/research_issue.md:8 and :9 (filed as #399) — The issue says `data-raw/network_features_prefilter.R` and `data-raw/network_features_exists.R` rerun the timings. The first no longer can, and the second can only in part. Both capture the walk's SQL by replacing `frs_db_query()`, and since #244 `frs_network_features()` reads through `.frs_db_get()` (`R/frs_network_features.R:352`, `:365`, `:408`). That commit moved the tests' mocks and touched neither script.
  - Evidence: with the database calls stubbed, `new_sql()` (prefilter) and `captured_sql()` (exists) both stop with `!is.null(walk) is not TRUE`, and one read goes past the mock. With `.frs_db_get()` routed back through `frs_db_query()`, the same harness captures the walk (1,240 characters).
  - Effect: a session told to retime on an idle server gets nothing from the first script, which stops at its first new-code run after spending up to ten minutes on the old one. The second stops on its default forms. Its end-to-end forms still work, and they gave the 41 s and 50 s: `NF281_FORMS=fn_ids,fn_exists Rscript data-raw/network_features_exists.R SETN`.
  - Fix: say on both lines that the capture must first move to `.frs_db_get()`, and on line 9 name the two forms and SETN. Change the file and #399's body together.
  - **Rule:** code-check.md "Documentation Staleness" ; code-check.md "A fix lands in one of two callers that share a harness"
- **[severity: fragile]** planning/active/research_issue.md:7 (filed as #399) — The line says `near_river_check.R` and the archive's probes made the Bulkley and province-wide counts. Both SQL probes in the archive filter on `BULK`. The province-wide figures (such as 50,280 of 83,642) are there only as prose in `findings.md` and a review file, with no query. The script's Bulkley comparison also needs a reference SQL file that is not in the repo; without it the script stops after its timings. A session would look for something to rerun and find nothing.
  - Fix: say that the province-wide counts have no kept query and must be written again, and that the script's comparison needs the reference file.
  - **Rule:** none
- **[severity: fragile]** planning/active/task_plan.md:30, :39, :43, :57 — Four sentences of the report disagree with another copy or with the source. None of them is in `planning/backlog.md` or #398, so no later move is planned from them.
  - Line 30: "one example also changes its id column". Two do: `frs_feature_find()`'s `col_id` and `frs_feature_index()`'s `col_feature_id`, as `umbrella_17.md:17` says.
  - Line 39: #300 is called the keying family's last open member. #353 is open too, in batch 15 on the persist key, and the #361 sweep's archived plan counts it in that family. The order of the three moves does not change.
  - Line 43: move 12 "is being built", while progress.md:86 has its pull request #397 open. PR #388's R-CMD-check was pending on a new commit when read, not passing. Date the sentence 2026-12-22 or update it.
  - Line 57: move 14's branch also edits `.github/workflows/link-tests.yaml`, which batch 21 lists and batch 16 does not. Move 18 already waits on move 14, so no wait changes. This sentence was already corrected once, for "all four".
  - **Rule:** code-check.md "One fact derived twice" ; code-check.md "Documentation Staleness"
