# Code review, round 5 (the merge of PR #388 and the commit that records it)

## Checklist read

- `code-check.md`: the prose of the H3 sections under `## Mechanisms` (their `|` table rows skipped; lines cut at 420 characters), and "Documentation Staleness". The other sections not read.
- `code-check-infra.md`, `code-check-r.md`, `code-check-shell.md`, `code-check-spatial.md`: not read, as this round's narrowing says.
- index: only as it is printed in `CLAUDE.md`. The diff was taken from git (`git show HEAD`, `git diff origin/main...HEAD`), and the changed files from the checkout, not from the saved copies.

## Enumeration

**Set.** 57 units: 17 in the lines HEAD changed in `planning/backlog.md`, 14 for the branch's other lines there, 6 in #398, 5 for the merge commit, 15 in the archive's `README.md` (its HEAD change included). 56 hold and 1 is FALSE (the finding below). Read at bd0bdac4, with `origin/main` at 34eb92af, on 2026-12-23.

### 1. Lines HEAD changed in `planning/backlog.md`

1. Line 19, PR #388 is move 14: TRUE. Row 14 names it.
2. Line 19, merged on 2026-12-23: TRUE (`merged_at` 15:23:57Z).
3. Line 19, before this pass landed: TRUE. The branch is not on `main` and has no pull request yet.
4. Line 19, closing #365 and #370: TRUE. Both closed as completed at 15:23:58Z and 15:23:59Z, and the PR body carries both closing lines.
5. Line 49, "Two moves wait on an open one": TRUE. Of the open rows, 10 waits on 5 and 17 on 12. Row 5's waits (1, 3, 4, 6), row 8's (1, 3) and row 18's (14) are all ticked; rows 12 and 13 name none.
6. Line 49, move 10 waits on move 5, whose second pull request rewrites the key, the insert and the joins: TRUE. #322 is open and no pull request carries that piece. The wording is `main`'s.
7. Line 49, move 17 waits on move 12, whose loader fills the table: TRUE. PR #397 is open.
8. Line 49, move 18 waits on link's release that calls the exports: TRUE. link's `main` still takes all three with `getFromNamespace()`, its list still names three, its issue is open, and its newest release (v0.114.1, 2026-12-21) is older than the exports.
9. Line 49, move 14 added the exports, merged 2026-12-23: TRUE. `NAMESPACE` exports `frs_habitat_models`, `frs_near_river_specs` and `frs_sql_num`.
10. Line 49, moves 8 and 12 wait on none: TRUE of open moves. Row 8 still lists 1 and 3, both done.
11. Line 49, until 2026-12-20 they waited on others: TRUE. At 56b8f9b7 row 8 listed 5 and 10, and row 12 listed 5, 8 and 10. "For shared files alone" is `main`'s sentence with move 14 taken out.
12. Line 243, `tests/testthat/test-link_exports.R` without "a new": TRUE. The file is on `main`. `lanes` reads the line with no `UNKNOWN`.
13. Line 245, move 14 added an export beside each of the three: TRUE. The three internals are still there, and each export calls its own.
14. Line 245, link takes them with `getFromNamespace()`: TRUE (three calls in link's `R/` on its `main`).
15. Line 245, waits on link's release that calls the exports: TRUE. It agrees with row 18's state cell and #387's "Waits on".
16. Line 245, retiring one while a released link takes it stops link's runs: TRUE. link resolves each by name at run time and pins their arguments.
17. Line 276, #365 and #370 are move 14's member and umbrella, closed by PR #388's merge: TRUE.

### 2. The branch's other lines in `planning/backlog.md`

1. Line 19, "the open pull requests of moves 8 and 14 (#395, #388)": still true as the dated account of what was read on 2026-12-22. The clause HEAD added says the second has merged.
2. Line 19, 34 open issues, and the seven unplaced: still true. 34 are open now: the same set, less #365 and #370, plus #398 and #399.
3. Row 17: still true. Move 12 is open.
4. Row 18, waiting, `waits on` 14: still true. The tick on 14 clears that cell, and the state cell keeps the move waiting.
5. Line 51, the gradient clause: still true (three open issues with the label).
6. Order rows 19 and 20: still true. #388 changed neither `R/frs_break.R`, `tests/testthat/test-frs_break.R` nor `docker/`.
7. Order row 21, split from move 14, its own umbrella: still true.
8. Batch 19: still true. #388 left `R/frs_network.R`, `R/frs_break.R`, `R/frs_feature_find.R`, `R/frs_feature_index.R`, `data-raw/`, `vignettes/` and `inst/` alone, and added only two lines to each of its four help pages. The old view is still named in the places the batch lists.
9. Batch 19, "If move 8 has merged": still true. It has not (PR #395 is open).
10. Batch 20: still true. Nothing in `docker/` moved.
11. Batch 21, the list, the test that pins it and the step that compares the two lists: still true. `link_internals.R` now holds three entries, `test-link_contract.R` still pins them, and `link_tests.R` still compares.
12. Batch 21, who calls which internal: still true on the merged tree. The new callers are the exports, `test-link_contract.R` and `test-link_exports.R`, and the Touches line has all of their files.
13. Batch 21, `.frs_sql_num()` has callers across `R/`, and its export refuses input the internal answers: still true, run on the merged tree. For a vector of two and for a missing value the internal answers and the export refuses. The internal is called in 11 files under `R/`.
14. The 2026-12-22 tracks line and the #257 entry: still true. Move 8 is open, and #257 closed on 2026-12-22.

### 3. #398's body

1. "Waits on move 12 (#357)": still true.
2. "moves 5 (#322), 8 (#325), 10 (#355) and 14 (#370) are not waited on": still true. It does not call move 14 open.
3. Batch 19's claims about `frs_network()`, `frs_default_cols()` and the examples: still true (2.8 above).
4. "No call in fresh or in link's `R/` or `data-raw/` gives both (read 2026-12-22)": dated. #388 changed no call to `frs_break_find()`.
5. Batch 20's claims: still true. Nothing in `docker/` moved.
6. The body equals `umbrella_17.md` but for the final newline: TRUE. The same holds of #399 and `research_issue.md`.

No sentence in it was made false.

### 4. The merge commit, cbb01591

1. Its second parent is 34eb92af, the tip of `origin/main`: TRUE.
2. It brought in 13 commits, 11 of them not merges, and every one is on `origin/main`: TRUE. The merge itself is the only commit it adds that `origin/main` lacks.
3. `git show --remerge-diff` is empty: TRUE (0 bytes).
4. `planning/backlog.md` took both sides: TRUE. Row 14 and batch 16 are ticked as on `main`, and the branch's rows and batches are intact.
5. HEAD changes two files, `planning/backlog.md` and the archive's `README.md`: TRUE.

### 5. The archive's `README.md`

1. Sweep of 2026-12-22, built on 2026-12-23: TRUE (baseline and pass commits).
2. All 34 of the frozen set placed, seven with no place before: TRUE. The 34 count #396 itself, which is named only on the `**Verified:**` line, as `task_plan.md` says.
3. Move 17 and its members, waiting on move 12: TRUE.
4. Move 18 waits on a link release now that move 14 has merged: TRUE.
5. PR #388 merged while this pass was in review: TRUE. It merged at 15:23:57Z, between the round 3 fixes (15:23:02Z) and the round 4 fix (15:26:15Z). `planning/backlog.md` does record the merge.
6. #391, #392 and #393 on the gradient track, #257 recorded as closed: TRUE.
7. No issue closed by the sweep: TRUE. The four issues closed since 2026-12-22 are #385, #257, #365 and #370, none by this branch.
8. #399 filed, its file's oldest sections two months old, the next sweep places it: TRUE (2026-10-21). `unplaced` prints it.
9. `in-flight` came off #322 on the owner's answer, nothing carries its second pull request, move 5 is next: TRUE. The label went at 15:04:37Z, #396's body holds the answer, no open pull request, branch or worktree carries it, and `next` prints #322.
10. One wrong sentence corrected in each of #389 and #390: TRUE (edits at 15:09:48Z and 15:04:06Z).
11. Four rounds, ended on an enumeration: TRUE of rounds 1 to 4 and of `review-verdict.md`. See the note below.
12. "What it found had one shape": FALSE. The finding below.
13. Three of the ten findings sat inside an earlier round's fix, and cutting ended each: TRUE. The rounds hold 3, 3, 3 and 1 findings. The three are round 2's third (the clause on link's override files), one sentence of round 3b's third (the report's line 57) and round 4's. Commits 9d2f7df2, ac93656c and 73c5c3d1 cut them.
14. Two timing scripts capture from a function no longer called since #244, and #399 says so: TRUE. Both replace `frs_db_query()`; `frs_network_features()` reads through `.frs_db_get()` at three places, since bf6b88e1.
15. The drafts, the patch, and the filed issues being current: TRUE (3.6 above).

**Note, not a finding.** This round makes item 11 a count of the earlier rounds only, and `review-verdict.md` names 73c5c3d1, which is before the merge and HEAD's edits. Both need this round added when it closes, the verdict by its own step.

### Parser, on a copy of the file

- `list`: rows 5, 8, 10, 12 and 17 open, 13 and 18 waiting, the other eleven done, with no `WARN`. Agrees with the Lanes paragraph.
- `lanes`: no `UNKNOWN` and no path it cannot read. Two clashes are ordered, 10 on 5 and 17 on 12: the two moves the paragraph names. Move 13, the only open move in lane D, is `FREE` against every other, which agrees with "shares no file".
- `free`: moves 5, 8 and 12. Agrees: 10 and 17 are held back by an open move, 13 and 18 by their state.
- `unplaced`, over the 34 open issues: #396 (this sweep) and #399 (left for the next sweep). Agrees with the README.

Private text: the lines HEAD added were read for hosts, addresses, credentials, home paths and private repository names. None found.

## Findings

- **[severity: fragile]** planning/archive/2026-12-issue-396-backlog-sweep/README.md:5 — "What it found had one shape: a sentence that restated a source more widely than the reading behind it, or from an older version of it" does not hold for all ten findings. Some were too narrow, not too wide, and not from an older version.
  - Round 1's third: "three of batch 19's `man/` files" where the branch had changed all four. `git diff --stat e7efe4a9 8bb35d02` lists four, and 8bb35d02 (2026-12-21) is older than the sentence.
  - Round 2's second: "call one each" where `test-utils.R` and `data-raw/rear_wetland_floor_check.R` call two each. Both already did at e7efe4a9, the commit the pass was checked against.
  - Effect: none on a later move. It is the record's summary of the review, and it is wider than the rounds it sums up. "Most of what it found had one shape" is true.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
