# Code review, round 4 (the round 3 fixes and each copy of a fact they changed)

## Checklist read

- `code-check.md`: the prose of the H3 sections under `## Mechanisms` (their `|` table rows skipped; a few very long lines cut at 420 characters), and "Documentation Staleness". The other sections not read.
- `code-check-infra.md`, `code-check-r.md`, `code-check-shell.md`, `code-check-spatial.md`: not read, as this round's narrowing says.
- index: only as it is printed in `CLAUDE.md`. The diff was taken from git (`9d2f7df2..HEAD`), not from the saved diff file, and the changed files from the checkout at d35e0dac.

## Enumeration

**Set.** The diff changes 7 lines: 3 in `research_issue.md` and 4 in `task_plan.md`. `planning/backlog.md`, `umbrella_17.md` and `progress.md` have no changed line. Split into sentences and clauses: 27 units, of which 23 TRUE, 1 INCOMPLETE (finding 1) and 3 NOT A CLAIM. Then 9 checks of copies, all in agreement.

**How the scripts were tested.** Both scripts' functions were loaded and run with every database call stubbed. No timing was run. Row counts were read on a local fwapg in a read-only session.

### `research_issue.md`, filed as #399

1. Line 7, the three sections are dated 2026-10-21: TRUE. The file's header gives later dates only to other sections and to the SKGT count.
2. Line 7, "read the installed function body again, and re-derive the Bulkley and province-wide counts": NOT A CLAIM (instruction).
3. Line 7, "The queries kept are in" the script and the two probes: INCOMPLETE. Finding 1. No other script or SQL file in the repo holds one.
4. Line 7, `near_river_check.R` runs on one watershed group: TRUE. It takes one four-letter group and passes it as `aoi`.
5. Line 7, two SQL probes on the Bulkley: TRUE. `probe_bulk.sql` and `probe_order.sql` both filter on `watershed_group_code = 'BULK'`.
6. Line 7, none makes a province-wide count: TRUE. Every count in the three files reads the group's own table.
7. Line 7, "so those are written again": TRUE of the province-wide counts (2,013 and 50,280 of 83,642). They are in the archive as prose only.
8. Line 8, whether the function still sends the SQL timed: NOT A CLAIM (a question).
9. Line 8, `network_features_prefilter.R` took the timings: TRUE. Its log holds the table's three forms.
10. Line 8, it cannot rerun them as it stands: TRUE. `new_sql()` stops with `!is.null(walk) is not TRUE`, after one read goes past the mock.
11. Line 8, it captures the walk by replacing `frs_db_query()`: TRUE, for the old and the new form.
12. Line 8, `frs_network_features()` reads through `.frs_db_get()`: TRUE. Three calls, one per result, and no call to `frs_db_query()`.
13. Line 8, since #244: TRUE (commit bf6b88e1).
14. Line 8, "Move the capture first": NOT A CLAIM (instruction). Only the new form's capture moves: the old form is v0.44.0's source, which still reads through `frs_db_query()`.
15. Line 9, the end-to-end times include reading the arrays into R: TRUE for the array result.
16. Line 9, read without sf since #244 (2026-12-03): TRUE. #244 closed 2026-12-03T04:22Z.
17. Line 9, 41 s and 50 s for SETN: TRUE. The log's `fn_exists` runs are 39.3 and 42.0 s, its `fn_ids` runs 49.7 and 50.7 s, all on the CH view.
18. Line 9, `NF281_FORMS=fn_ids,fn_exists … SETN` reruns those two: TRUE. The first-form check admits `fn_ids`, SETN is a valid argument, and both forms go to `timed_fn()`, which calls `frs_network_features()` itself. Both ran to the end under stubs with 0 calls to the capture.
19. Line 9, the script's default forms stop on the same capture: TRUE. The defaults are `ids`, `exists_sql` and `distinct_sql`. `ids` runs first and is the one that calls `captured_sql()`, so the run stops there. The other two never call it, but the script refuses a list that does not start with an ids form.

### `task_plan.md`

20. Line 30, batch 19's gate, shared help and test file: TRUE.
21. Line 30, 0 rows and 375,962: TRUE, counted today.
22. Line 30, `frs_network()` accepts the table's column names, so no new argument: TRUE (`wscode_col`, `localcode_col`; the table has `wscode` and `localcode`).
23. Line 30, two examples also change an id column: TRUE. `frs_feature_find()`'s `col_id` and `frs_feature_index()`'s `col_feature_id` both name `fish_observation_point_id` today. Reworded in round 3; it now holds.
24. Line 30, no call gives both `threshold` and `classes`: TRUE. Fresh's 15 calls were parsed and link's three on `origin/main` read; link's pass `classes` alone.
25. Line 39, move 5's second pull request closes #300, move 10 waits on it, freed on 2026-12-23: TRUE (#322's "Two pull requests", the moves table, #396's body). Reworded in round 3; it now holds.
26. Line 43, on 2026-12-22 #395 and #388 were open with passing checks, move 12 was being built, and #397 has opened since: TRUE. Each head's three runs that day succeeded, by 18:08Z and 02:27Z. The park commit is 18:29Z and #397 opened at 20:11Z. The fwapg sentence after it is TRUE too: fwapg#36 and fwapg#60 are both open. Reworded in round 3; it now holds.
27. Line 57, no unordered pair needs the other's code, no `waits on` changes, no Touches line is narrowed: TRUE. The backlog diff changes no existing row or Touches line. The rest of the line ("whichever merges second brings `main` in") is NOT A CLAIM. The sentence that listed the branches' extra files is gone, and nothing else in the plan leans on it.

### Copies of the changed facts

28. #398's body equals `umbrella_17.md`, and #399's equals `research_issue.md`, apart from final newlines: TRUE (5,399 and 2,094 characters, identical).
29. The scripts, SETN, `.frs_db_get()` and the walk counts: no copy in `planning/backlog.md`, `task_plan.md`, `progress.md`, `umbrella_17.md`, #389, #390 or #398.
30. The two id columns: `umbrella_17.md` line 17, #398 and `planning/backlog.md` batch 19 name the same two. #390 gives `observation_key` as the id and does not contradict them.
31. The row counts 0 and 375,962: the same in `planning/backlog.md` and #390.
32. `frs_default_cols()` and the ten columns: #390, #398 and `planning/backlog.md` agree, and the table has all ten.
33. #300 and move 5: no copy still calls it the keying family's last open member.
34. Move 12's state: `progress.md` line 86 (its pull request opened since the park) agrees with `task_plan.md` line 43.
35. No call gives both arguments: `planning/backlog.md` batch 19 and #398 agree.
36. #389: none of the changed facts is in it, and its account of `docker/README.md` still agrees with #398 and batch 20.

Private text: the changed lines were searched for host names, addresses, credentials, home paths and private repository names. Nothing found.

## Findings

- **[severity: fragile]** planning/active/research_issue.md:7 (filed as #399) — The line tells a session to re-derive the Bulkley and province-wide counts, says where "the queries kept" are, and says only the province-wide ones must be written again. A reader concludes that the Bulkley counts have kept queries. Most do not. **This sentence was already reworded in round 3.** Round 3b asked for the reference file to be named as well, and that half was not taken up.
  - The Bulkley counts in the three sections, each traced to a query:

    | count in the walk file | kept query |
    |---|---|
    | 2,426 rows with no local code | `near_river_check.R` (`counts`) |
    | 238 edge-1100 rows with no local code | `near_river_check.R` (`side_nocode`) |
    | of 358 edge-1100 rows | none |
    | 574 of 1,624 edge-1450 rows on side lines | none |
    | 1 nested-code main-flow row | none; the script tests this per sampled start and does not count rows |
    | 6 of 2,462 sampled walks shorter | the script, only when given a reference SQL file kept outside this repo; without it the script stops first. The rows are in `data-raw/logs/near_river_259/bulk_compare.csv` |
    | a 17.8 km gap | none |

  - The two probes print other things (targets within 1 km, connector order), and none of these counts.
  - Effect: the session runs the script and the probes, gets two of the counts, and then looks for queries that do not exist or for the reference file. Nothing is lost, but the issue misstates the work.
  - Fix, in the file and in #399's body together. Replace the last sentence of line 7 with: "Few of the queries are kept. `data-raw/near_river_check.R`, which runs on one watershed group, gives the 2,426 and the 238. The 6 of 2,462 is in `data-raw/logs/near_river_259/bulk_compare.csv`, and making it again needs a reference SQL file kept outside this repo. The two SQL probes in `planning/archive/2026-10-issue-259-near-river/` give none of these counts. Every other count, the province-wide ones included, needs its query written again."
  - For the session that takes #399, not for this branch: in that CSV the six shorter walks differ by 24 to 67 m on the centreline, where the walk file says 14 to 67 m.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
