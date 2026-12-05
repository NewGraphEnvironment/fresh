# Code check, round 3: Backlog sweep 2026-12-05 (#369)

## Checklist read

- code-check-infra.md: in full (prose and evidence blocks, table rows skipped). Nothing in it applies to a diff that touches only `planning/` and two issue bodies.
- code-check.md: the prose of all fourteen H3s under `## Mechanisms` (table rows and evidence blocks skipped). The headings this diff uses are "A guard's scope, escape hatches, and remedies" (its paragraphs on restatements, quantifiers and compression) and "One fact derived twice". No heading under "Rules that stand alone", "Security" or "Spreadsheets and PDFs" names a tool or shape this diff uses, so none was read.
- code-check-r.md: 0 headings read. The diff holds no R code.
- code-check-shell.md: 0 headings read. No shell, sed, git or `gh` code is changed; the resume block is `/planning-init`'s template.
- code-check-spatial.md: 0 headings read. No spatial code is changed.

## The mechanism

A summary claim (a count, a member list, a "move X edits Y", a universal quantifier) is written once, from memory, from a template or from an earlier version of the list it summarises. It is then not re-derived when that list changes. Rounds 1 and 2 were this mechanism in three forms:

- A count left behind when its list grew: "Four defects" after #362 joined, and "two `man/` files" after review finding 3 added a third.
- A reason written from memory, not read from the Touches lines: "moves 5 and 10 edit `R/frs_habitat.R`".
- A scope quantifier never measured: "all owned by moves 5, 8 and 10".

The mechanism reaches every place in this diff that restates another artifact:

- the Moves `(N issues)` cells, the Order `issues` counts and the batch paragraphs (against the members tables and #355's or #370's body);
- every "waits on ... because move X edits Y" (against the Touches lines and the `lanes` output);
- the recorded `lanes` output in `findings.md` and `task_plan.md` (against `lanes` over the final file);
- the plan's placed count and its quantifiers (against the frozen set and the ticked batches);
- the claims about link and the workflow (against link's code and `.github/scripts/link_tests.R`);
- the two issue bodies (against `findings.md`'s drafts).

Three claims in that set are still false. One is a regression: the last sweep's own review (#361, `review-plan.md` item 10) flagged the same sentence and had it reworded, and this pass's plan wrote the old sentence again.

## Findings

- **[severity: fragile]** planning/active/task_plan.md:81 says "None was closed or transferred, and none was left open in a ticked batch." That is false. #304 is open (it is in the frozen set and on `gh issue list --state open`), and it is still a member of ticked batch 7: Order row 7, and batch 7's paragraph, "the GEOS move (#304)", under `- [x] Carried by move 7`. It is placed by open batch 14 as well. This exact sentence was flagged false in the previous sweep (`planning/archive/2026-12-issue-361-backlog-sweep/review-plan.md:17`, item 10) and reworded there to "#304 is also named in ticked batch 7, but open batch 14 is what places it" (`task_plan.md:88` of that archive). This pass re-wrote the template wording, so the error comes back each sweep. The text is archived as the sweep's placement record. Suggested fix: restore the #361 wording.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/active/findings.md:54 ("Lanes over the draft") records `CLASH 10 14` as (`R/frs_habitat.R`, `R/utils.R`, `man/frs_habitat_connect.Rd`, `NEWS.md`, `CLAUDE.md`). `backlog_moves.sh lanes` over the committed `planning/backlog.md` prints `CLASH 10 14: R/frs_habitat.R, R/frs_habitat_predicates.R, R/utils.R, man/frs_habitat_connect.Rd, NEWS.md, CLAUDE.md`, and `task_plan.md:60` and `review-plan.md` finding 5 both say `R/frs_habitat_predicates.R` joined that pair. The measurement was taken before review finding 5 widened batch 11's Touches, and it was not re-run or annotated. So the findings file contradicts its own `## Backlog edits` diff and the plan. Suggested fix: add `R/frs_habitat_predicates.R` to that pair, or mark the line as the pre-review draft's output.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** planning/active/task_plan.md:20 justifies keeping the exports out of `frs_link_internals` with "an export added there would fail every PR's internals check". That is not what `.github/scripts/link_tests.R:237-244` does. It fails only when the PR's internals verdict differs from link's and the base does not show the same difference (`shared_diff`). An entry added to the list fails the PR that adds it. Once that difference is on `main`, later PRs show it on both sides and pass. The decision itself stands, since the PR that adds the entry goes red. But the stated mechanism ("every PR") overstates what the script does, and a move 14 planner reading it would misjudge what the workflow catches. Suggested fix: "the PR that added it would fail the internals check".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## The walk (every count, "move X edits Y" and quantifier in the diff)

All checked on 2026-12-05 against `origin/main` 777c0f7, the committed `planning/backlog.md` and GitHub.

| claim | where | verdict | source |
|---|---|---|---|
| "against 30 open issues"; unplaced #362, #365 | backlog Verified line | holds | open list is 31 now, 30 plus #370 filed later; frozen set is 30 lines |
| move 10 "(6 issues)" | Moves row 10 | holds | batch 11 has 5, batch 15 has 1 |
| move 14 "(1 issue)"; Order 16 "1" | Moves row 14, Order 16 | holds | batch 16: #365 |
| Order 11 lists 5 issues, count 5 | Order 11 | holds | #355 members table |
| move 14 waits "5, 8, 10, 12" | Moves row 14 | holds | `lanes`: CLASH with 5, 8, 10 and 12; FREE with 13 |
| "Move 14 edits `R/utils.R`, `R/frs_habitat.R`, `_pkgdown.yml` and `CLAUDE.md`, so it runs after every open lane A move" | Lanes sentence | holds | batch 16 Touches; open lane A moves are 5, 8, 10 and 12 |
| "exporting edits the files moves 5, 8, 10 and 12 edit" | Order 16 | holds | `lanes` |
| "Five defects", five issues named | batch 11 | holds | members |
| "Waits on move 5, which edits `R/utils.R` and `R/frs_habitat_overlay.R`" | batch 11, unchanged text | holds (a partial list) | batch 2 Touches |
| "Moves 8 and 12 wait on this one, since all three edit `CLAUDE.md`" | batch 11, #355 | holds | rows 8 and 12; Touches lines |
| "Waits on move 5 (`R/utils.R`, `R/frs_habitat_classify.R`, `R/frs_habitat_overlay.R`)" | #355 body | holds | batch 2 ∩ batch 11 |
| "all four edit `CLAUDE.md`, moves 5 and 10 edit `R/utils.R`, move 10 also edits `R/frs_habitat.R`, move 8 edits `_pkgdown.yml`" | batch 16, #370 | holds | batch 2, 8, 11, 13 and 15 Touches |
| "four internals" and their files | batch 16, #370, findings | holds | definitions at `R/frs_habitat.R:1567`, `R/utils.R:232` and `:2242`, `R/frs_habitat_predicates.R:389` |
| link's four call sites match | batch 16, #370 | holds | link `R/lnk_config.R:410`, `lnk_discharge.R:412`, `lnk_persist_write.R:377`, `lnk_pipeline_connect.R:101` |
| link's `getFromNamespace()` R files are those four plus the preflight | findings | holds | code search over link |
| no link open issue or PR for `getFromNamespace` or "fresh internals" | batch 16, #370 | holds | search: 0 of each type |
| "which move 9 did not touch" (`R/`, `NAMESPACE`, `man/`, `_pkgdown.yml`) | #370, #365 | holds | PR #368's file list |
| "Renaming `.frs_sql_num()` alone would reach ten more `R/` files" | task_plan:19 | holds | 11 files call it, `R/utils.R` included |
| "an export added there would fail every PR's internals check" | task_plan:20 | **false** | `link_tests.R:237-244` (finding 3) |
| "Batch 16's Touches names three planned `man/` files" | task_plan:17 | holds | batch 16 Touches |
| batch 11 Touches gains predicates; "its only new pair is with move 14" | task_plan, review-plan 5 | holds | `lanes`; no other open batch names that file |
| four `LANES-NEW` pairs and their files | task_plan:60 | holds | `lanes` output |
| the same pairs | findings:54 | **false** for 10/14 | `lanes` output (finding 2) |
| "Move 14 is free beside move 13" | task_plan | holds | `FREE 13 14` |
| "Sweep: 1 moves, 1 batches, 0 closures, 30/30 placed" | task_plan:7 | holds | |
| "14 in batches" (the list) | task_plan | holds | 1+2+5+1+2+2+1 |
| "5 singles", "5 on tracks", "5 move umbrellas" | task_plan | holds | Singles section, Tracks line, open moves 5, 8, 10, 12 and 13 |
| "none was left open in a ticked batch" | task_plan:81 | **false** | #304 in ticked batch 7 (finding 1) |
| "Moves 8, 10, 12 and now 14 wait on it" (move 5) | task_plan ranked 1 | holds | Moves rows |
| "three of its members reach code link calls" | task_plan ranked 2 | holds | batch 11 text (#352, #349, #351) |
| "next in lane A once moves 5 and 10 are ticked" (move 8) | task_plan ranked 3 | holds | row 8 waits on 1, 3, 5, 10; 1 and 3 ticked |
| "One open PR, #348", which edits the rules YAML only; no Touches names it | findings | holds | `gh pr list`, PR files, grep over Touches |
| PR #360 merged | findings | holds | merged 2026-12-04 |
| 13.3 km to 37.4 km coho lake rearing; lakes and reservoirs of at least 2 ha | batch 11, #355, task_plan | holds | move 11 archive `findings.md:54`; #362 body |
| "no test calls `frs_habitat_species()`" | batch 11, #355 | holds | only a comment in `helper-test_names.R` |
| `build_wb_pred()` nested in `frs_habitat_predicates()` | batch 11, #355 | holds | `R/frs_habitat_predicates.R:293` |
| `link-tests` runs on every pull request | task_plan | holds | `on: pull_request:` with no `paths:` |
| `frs_habitat_connect()` is exported | findings, batch 16 | holds | `NAMESPACE:26` |
| move 14's umbrella has no label, like move 9's | task_plan | holds | #370 and #354 labels empty |
| #355 and #370 live bodies equal the drafts in findings | — | holds | diff, blank lines ignored |
| issue titles in both members tables; #365 is #329's second part | #355, #370 | holds | `gh issue view` |
| `#9001` replaced by #370 | backlog | holds | carry line, row 14, Order 16 |
| parser: 7 cells per row, carry line well formed | backlog | holds | `backlog_moves.sh list`, `next`, `free`, `lanes` run clean |
| private information | all added text | none found | the resume path is the accepted precedent |

index, diff and changed files read from file
