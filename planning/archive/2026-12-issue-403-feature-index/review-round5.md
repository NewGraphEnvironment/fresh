# Review round 5: the merge of origin/main (0.64.0) into the branch

Scope: merge commit 187ad4aa (parents 4bb58a7a and e9e7af1b = origin/main), its hand resolution of `NEWS.md` and the auto-merged `R/frs_near_river.R` and `man/frs_near_river.Rd`.

## Checklist read

- code-check-infra.md: in full.
- code-check.md: the prose of all fourteen H3s under `## Mechanisms` (table rows skipped), and "Documentation Staleness". The other standalone, Security and Spreadsheets headings name nothing this merge uses (about 20 not read).
- code-check-r.md: "Inserting a helper between a roxygen block and its function rebinds `@export`" (including its duplicate-helper paragraph). The rest name tools or shapes this merge does not use (the rest of its headings, well over 100, not read).
- code-check-shell.md: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "Git plumbing calls whose default answers a different question", "A failed `git fetch` leaves the comparison you make next reading stale refs". The rest name nothing this merge uses (the rest of its headings, not read).
- code-check-spatial.md: no heading names anything this merge uses (none read).

## What was checked

- Resolution (`git log -p --first-parent --remerge-diff`): only `NEWS.md` differs from git's own merge. The conflict markers were removed, the development heading and its one bullet kept whole above `# fresh 0.64.0`, a blank line separates them, and every 0.64.0 bullet and sub-bullet is kept unchanged.
- `git diff origin/main HEAD -- NEWS.md` adds only the four-line development section, so nothing of main's NEWS was dropped. `news_check.sh origin/main` prints `NEWS_CHECK: ok`. `DESCRIPTION` stays at 0.64.0 (same as main), which fits a patch bump at merge.
- No conflict markers remain anywhere in tracked files, and `git diff --check` over NEWS.md, R and man is clean.
- Files both sides touched since merge base 63284382: `NEWS.md`, `R/frs_near_river.R` and `man/frs_near_river.Rd` only. All other branch files come through unchanged (`git diff origin/main HEAD --stat`: 34 files, all the branch's own).
- `R/frs_near_river.R` against origin/main differs only in the branch's two help-sentence edits ("about a third of connectors" changed to "some connectors"), one in the exported roxygen at lines 25-26 and one in the `@noRd` walk-SQL doc at 564-565. Main's extent changes (the `to` param text, `shape`/`cols_seg`, `.frs_extent_required`, `.frs_extent_fit`/`.frs_extent_add`) are all present unchanged. Against 4bb58a7a it differs only by main's hunks.
- `man/frs_near_river.Rd` against origin/main differs only in the matching sentence (lines 108-109), and against 4bb58a7a only in main's `to` param text. Roxygen and Rd agree on both. No duplicated or contradicting connector sentence: every "connector" line in the file and the Rd is read and agrees, and the `@noRd` copy has no Rd.
- The merge-hazard check (code-check.md, "A fix lands in one of two callers that share a harness", the merge paragraph): main's added lines were grepped for the old wording of the branch's changed facts ("about a third", "third of connectors", "side line", the 17.8 km jump, `frs_feature_index`/`frs_feature_find` claims, the BULK connector counts). No hit is in R/, man/, CLAUDE.md or research/. The one `frs_feature_index()` mention is in #322's archived findings, a dated record. The remaining "About a third of edge 1450 connectors" line is the branch's own re-verified research statement (574 of 1,624), unchanged by the merge.
- Code interaction: every internal helper `R/frs_feature_index.R` calls still exists exactly once at HEAD. Main changed `.frs_key_match()`'s signature, and the branch does not call it. `frs_feature_index()`'s body has no inline `<a>.id_segment = <b>.id_segment` literal (only in roxygen examples, which do not reach the namespace), so it cannot trip `test-habitat_partition_293.R`'s namespace join guard. No top-level function name is defined twice in R/. NAMESPACE is identical to main's.
- Private text: the lines the resolution touched were checked for home paths, host names and private repository names. None found.

## Clean

No issues found.

index, diff and changed files read from file
