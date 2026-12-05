# Code-check round 1: backlog sweep 2026-12-05 (#369)

## Checklist read

- code-check-infra.md: in full (prose and evidence blocks; nothing in it applies to a diff that touches only `planning/`).
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows skipped), with "A guard's scope, escape hatches, and remedies" (its paragraphs on restatements and population claims) and "One fact derived twice" as the headings this diff uses. "Documentation Staleness" was also read. The other 20 headings under "Rules that stand alone", "Security" and "Spreadsheets and PDFs" were not read: none names a tool or shape this diff uses.
- code-check-r.md: no heading read. The diff holds no R code. All headings unread.
- code-check-shell.md: no heading read. The diff holds no shell code; the resume block's git commands are copied from `/planning-init`'s template. All headings unread.
- code-check-spatial.md: no heading read. All headings unread.

What was checked against `origin/main` (777c0f7) and GitHub:
- The planned `## Backlog edits` diff, with `#9001` changed to `#370`, applied to `planning/backlog.md` at 777c0f7 gives exactly the committed file (`cmp` identical).
- Every Moves and Order row has 7 cells. The `### 16.` heading and its `- [ ] Carried by move 14, #370` line are well formed.
- Every Touches path in batches 11 and 16 exists on `origin/main`, apart from the three `man/` files marked "a new".
- The function locations hold: `.frs_run_connectivity` is at `R/frs_habitat.R:1567`, `.frs_sql_num`, `.frs_waterbody_tables`, `.frs_rule_ha_min` and `.frs_habitat_models` are in `R/utils.R`, and `.frs_near_river_specs` is in `R/frs_habitat_predicates.R:389`.
- `build_wb_pred()` is nested in `frs_habitat_predicates()`.
- The `<sp>_lake_rearing` `frs_classify()` call tests channel width and reads lakes only.
- No test calls `frs_habitat_species()`: the only hit is a comment in `helper-test_names.R`.
- `link_tests.R` compares the two internals lists with `setdiff`.
- The live bodies of #355 and #370 equal the `findings.md` drafts, bar trailing newlines.
- Issue titles and states hold: #362, #365 and #370 are open, and #338 is the sweep that filed #355.
- #362's body says "One change can close both".
- link has `.lnk_fresh_required_internal_formals()` and no open issue matching `getFromNamespace`, `"fresh internals"` or `lake_rearing`.
- The org code search finds no `frs_habitat_species` call outside fresh.
- No private host, port or credential appears. The resume block's `~/Projects/repo/fresh` path has precedent in archived PWF on main.

## Findings

- **[severity: fragile]** planning/backlog.md:186 (batch 16's last sentence) and #370's live body, the paragraph after the Done when. The sentence reads "Waits on moves 5, 8, 10 and 12: all edit `CLAUDE.md`, moves 5 and 10 edit `R/utils.R` and `R/frs_habitat.R`". Move 5 (batch 2) does not edit `R/frs_habitat.R`. Batch 2's Touches line has no `R/frs_habitat.R`, and the plan's own `lanes` result puts `CLASH 5 14` on `R/utils.R` and `CLAUDE.md` only (task_plan.md, "Lanes"). The wait itself is still correct, since moves 5 and 14 share `R/utils.R` and `CLAUDE.md`. But the stated reason names a file move 5 does not touch, in the file and in the public umbrella. Whoever plans move 14 would believe move 5 changes `R/frs_habitat.R` under it. Suggested fix: "move 5 edits `R/utils.R`, move 10 edits `R/utils.R` and `R/frs_habitat.R`", in both places.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/backlog.md:146 (batch 11's paragraph). It still opens "Four defects in what the connectivity step and the habitat readers take from their inputs" and lists four issues. This pass added #362 as a fifth member, in the same paragraph and in Order row 11, which now counts 5. The count was not updated when the sentence about the member was added, so the paragraph disagrees with its own Order row and with #355's live members table, which lists five issues. Suggested fix: "Five defects", or say #362 is the second half of #330's defect.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "One fact derived twice"

index, diff and changed files read from file
