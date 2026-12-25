## Checklist read
- `code-check-infra.md`: in full.
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (table rows skipped), plus "Documentation Staleness", "Do not edit files a long test run is reading" and "Secrets in Committed Files". The other 22 of 39 headings by index line only.
- `code-check-shell.md`: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "Git plumbing calls whose default answers a different question", "A failed `git fetch` leaves the comparison you make next reading stale refs". The other 74 of 77 by index line only.
- `code-check-r.md`: no section read, 138 by index line only. The hand resolution is Markdown and holds no R.
- `code-check-spatial.md`: no section read, 103 by index line only. The hand resolution holds no spatial code.
- index, diff and changed files read from file

## Clean
No issues found. Reviewed: merge commit 6fcaca86 (parents 2b1d0eb8 and 495ad8e3, merge base a904e9f9).

- **NEWS.md is an exact splice.** Split at its `# fresh` headings and compared as bytes, the merged file equals the branch's development section, then main's `# fresh 0.65.0` section, then the branch's remaining sections, with nothing added or dropped. The six development bullets match the branch and the three 0.65.0 bullets match main. No heading or bullet is repeated, and there are no carriage returns.
- **Main's released sections** are byte-identical to main except `# fresh 0.22.0`, which differs by the one indicator-coercion phrase the branch corrected on purpose. Git merged that phrase itself; it is not part of the hand resolution.
- **No conflict markers** in any tracked file of the merge commit.
- **Every other file is git's own merge.** Remerge-diff lists NEWS.md alone. A three-way comparison of mode and blob over all 1214 paths found only NEWS.md and CLAUDE.md changed on both sides, and every other path equal to the side that changed it. The two CLAUDE.md edits are on different lines, and both are present.
- **Versions:** DESCRIPTION and CITATION.cff are main's files unchanged, at 0.65.0.
- **The two sides together:** main changed the break finder's arguments, the fish observations table and the docker text; the branch changed lake rearing, spawn rule validation, blank cluster directions, the whole-group write and the overlay help. None of main's added lines outside `planning/` restates an old form of what the branch changed, and none of the branch's added lines uses the retired observations view or the old `threshold` / `classes` wording. The `frs_break_find()` calls in `R/frs_habitat.R`, and the one inside `frs_break()`, each give `threshold` or `classes`, never both, so main's new refusal does not reach them.
- **Private text:** the resolved bullets were searched for home paths, local host addresses and local env files; none found.

Not run: the test suite, as instructed. Origin was not fetched; `origin/main` in the checkout read 495ad8e3.
