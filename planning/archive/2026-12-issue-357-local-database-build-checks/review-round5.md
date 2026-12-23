# Code check, round 5: the merge of main (#357)

## Scope

Merge commit 7633d044 (HEAD) in /Users/airvine/Projects/repo/fresh-357, parents 680a6677 (branch's reviewed head) and 46ab47b3 (origin/main, unchanged since the merge); merge base 6081735f.

Read:
- `git log -p --first-parent --remerge-diff 680a6677..HEAD` for NEWS.md and research/README.md (the two hand-resolved conflicts).
- The full current NEWS.md head and research/README.md, against `origin/main` and `680a6677` copies (`git diff 46ab47b3 HEAD` and `git diff 680a6677 HEAD` on both files).
- Files changed on both sides since the merge base: only CLAUDE.md, NEWS.md and research/README.md. CLAUDE.md's diffs from each parent were compared hunk by hunk.
- The branch's helper-db.R, helper-test_names.R and test-test_table_names.R changes, against every test, helper and data-raw script main added or changed (test-link_exports.R, test-habitat_exits_85.R, helper-break_exits_85.R, helper-sql_baseline_85.R, test-sql_baseline_85.R, test-frs_db_conn.R, test-frs_habitat_schema.R, test-frs_break.R and the others in `git diff --name-only 6081735f 46ab47b3 -- tests/ data-raw/*.R`).
- DESCRIPTION version on each side, and research/README.md link targets in HEAD.

## Checklist read

From /Users/airvine/Projects/repo/soul/conventions/. "In full" means I read the section body, and its evidence table where it has one.

- **code-check.md:** in full, the `## Mechanisms` intro, "A shared working tree, and what generators leave in it", "One fact derived twice", "Documentation Staleness" and "A link to a repo-hosted artifact must be *tracked*, not merely present". For the other 13 mechanisms and the other stand-alone, Security and Spreadsheets/PDFs rules (about 30 sections), I read the heading list (`grep '^##'`) and the one-line index in the loaded CLAUDE.md, not the bodies.
- **code-check-r.md:** in full, "Tests that silently do not run", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package" (the first two of its three shapes; the child-`Rscript` part was cut off in my read) and "testthat's failure snapshots land in `tests/` and ride in on `git add -A`". For the rest of the file (about 150 sections), the index lines only.
- **code-check-shell.md:** in full, "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "Git plumbing calls whose default answers a different question" and "A failed `git fetch` leaves the comparison you make next reading stale refs". For the rest of the file (about 90 sections), the index lines only.

Re-checks this reading prompted, all read-only:
- **"`git diff a..b` compares TIPS".** The both-sides file list comes from merge-base diffs. The two-dot `git diff 46ab47b3 HEAD` comparisons are the question I meant: HEAD contains main, so the diff shows exactly what the merge adds over main.
- **"Git plumbing calls whose default answers a different question".** I re-ran the both-sides intersection with `git diff --no-renames --name-only`. It gives the same three files: CLAUDE.md, NEWS.md and research/README.md. I re-ran the research link check with `git ls-tree --full-tree` in place of `git cat-file -e`, and all 11 targets are tracked in HEAD.
- **"A failed `git fetch` leaves the comparison you make next reading stale refs".** `git ls-remote origin refs/heads/main` gives 46ab47b3, the merge's second parent, so main had not moved and the comparisons were against current main.
- **"testthat's failure snapshots land in `tests/` and ride in on `git add -A`".** HEAD tracks no `_problems/` or `testthat-problems.rds`.
- **"Documentation Staleness".** I took the fact the branch changed, the gate helpers renamed from `local_fwapg_indexpoint()` and `frs_indexpoint_current()` to `local_fwapg_current()` and the two keys, and grepped the whole merged tree for copies of it. No copy survives outside planning/archive, and main added none.
- **"Under `R CMD check`" and "Tests that silently do not run".** The merge changes neither how the test-name guard reads its files nor any skip, so neither section bears on it. Main's new tests passed the same guard logic on main.

## Findings

None.

What I checked to conclude that:
- **NEWS.md.** `git diff 46ab47b3 HEAD -- NEWS.md` is exactly five added lines at the top: the `# fresh (development version)` heading, the #334 and #336 bullets, and a blank line. So the 0.63.0 and 0.62.0 sections and everything below are byte-identical to main. `git diff 680a6677 HEAD -- NEWS.md` adds only main's two released sections, between the development section and 0.61.3, so the branch's bullets are unchanged and stay under the development heading. No conflict markers. The only repeated non-blank line is `**Documentation.**`, which appears twice on main too, so it was there before the merge. DESCRIPTION reads 0.63.0 (main's); the branch never changed the version, so the patch bump at merge cuts 0.63.1 from the development section.
- **research/README.md.** HEAD has 11 rows: the 9 shared rows plus `bcfishobs_observations.md` (from the branch, first) and `gradient_breaks.md` (from main). Against each parent the diff is that parent's missing row and nothing else. Every link target exists in HEAD under research/. No markers anywhere in the tree (`git grep` for `<<<<<<< ` and `>>>>>>> ` at line start in HEAD).
- **CLAUDE.md (auto-merged).** The branch's hunks (the fwapg trial recipe, the two-key gate prose, the `subbasin-query` observations bullet) and main's hunks (the link exports sentence, the architecture lines, the daemon-probe sentence, the gradient-breaks section, the reporter note) touch separate lines. `git diff 46ab47b3 HEAD -- CLAUDE.md` is exactly the branch's two hunks, so neither side lost or duplicated text. Neither side's text speaks to what the other changed.
- **helper-db.R against main's tests.** Main did not touch helper-db.R. The branch's version drops only `frs_indexpoint_current()` and `local_fwapg_indexpoint()`. Neither name appears anywhere in HEAD outside planning/archive. Every helper main's new tests call (`skip_if_no_conn`, `frs_test_tbl`, `local_frs_test_schema` and the rest) is still defined. None of main's new or changed tests or data-raw scripts reach the fwapg gate, `FRESH_FWAPG_*`, `fwa_locatealong` or `fwa_watershedatmeasure`.
- **The test-name guard.** The branch's change to `helper-test_names.R` is a comment, and its change to `test-test_table_names.R` is one fixture string, renamed to `local_fwapg_current()`. The guard's scanning logic is the same code main's new files already passed on main, and the connector it learns from helper-db.R still exists under its new name.

**Rule:** none
