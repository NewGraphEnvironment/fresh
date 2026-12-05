# Code check, round 4: Backlog sweep 2026-12-05 (#369)

## Checklist read

- code-check-infra.md: read in full (prose and evidence blocks; `|` table rows skipped). Nothing in it applies to a diff that touches only `planning/` and two issue bodies.
- code-check.md: the prose of all fourteen H3s under `## Mechanisms` (table rows skipped). The ones this diff uses are "A guard's scope, escape hatches, and remedies" (restatements, compression, quantifiers, terminating by enumeration) and "One fact derived twice". No heading under "Rules that stand alone", "Security" or "Spreadsheets and PDFs" names a tool or shape the diff uses, so none was read.
- code-check-r.md: 0 headings read. The diff holds no R code.
- code-check-shell.md: 0 headings read. No shell, sed, git or `gh` code is changed. The resume block is `/planning-init`'s template.
- code-check-spatial.md: 0 headings read. No spatial code is changed.

## Round 3's fixes

All three are true and present in every copy:

- task_plan.md:81 now reads "#304 is also named in ticked batch 7, but open batch 14 is what places it". #304 is open, sits in Order row 7 under a ticked carry line, and is in open batch 14. No other copy still says "none was left open in a ticked batch".
- findings.md:54 and task_plan.md:60 both give `CLASH 10 14` with `R/frs_habitat_predicates.R`. `backlog_moves.sh lanes` over HEAD prints the same six files. review-plan.md finding 5 ("adds it only to the existing 10/14 pair") holds.
- task_plan.md:20 now reads "the PR that added an export there would fail the internals check". That matches `shared_diff` at `.github/scripts/link_tests.R:236-244`. No copy still says "every PR".

## Findings

- **[severity: fragile]** planning/active/task_plan.md:24 and :88: two member lists leave out batch 11's Touches change.
  - What is wrong: task_plan.md:24 lists the #355 body edits as four: the opening line's reservoir clause, the **Why here**, the #330 gate bullet and the #362 row. The live body was diffed against its previous revision (GraphQL `userContentEdits`, 2026-12-04T15:25Z against 2026-12-05T07:24Z). It changes five things: the fifth is batch 11's **Touches**, which gained `R/frs_habitat_predicates.R`. findings.md:116 lists all five. task_plan.md:88 (Phase 1) has the same gap. Its list of what the `## Backlog edits` diff applies omits batch 11's Touches line, which the diff and the committed `planning/backlog.md` both change.
  - Why it happened: both sentences are in the baseline commit a309288a word for word. They were written before review finding 5 added `R/frs_habitat_predicates.R` to batch 11's Touches, and they were not re-derived when that list grew. This is the mechanism round 3 named.
  - Why it matters: progress.md:62 says #355's body was edited with "only the changes the plan names". Read against task_plan.md, the Touches edit (a change to the file list the lane parser reads) looks like an unplanned edit. Read against findings.md, it does not. The plan and its findings now disagree about what was authorised. The archived plan is the sweep's record, so the disagreement outlives this branch.
  - Suggested fix: add "batch 11's **Touches** (`R/frs_habitat_predicates.R`)" to task_plan.md:24, and "batch 11's Touches line" to the parenthetical at task_plan.md:88.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a restatement as a member list); code-check.md "One fact derived twice" (two lists of one edit, from two producers)

- **[severity: fragile]** planning/active/task_plan.md:41 says "No link open issue or PR names lake rearing."
  - What is wrong: the claim is false as written. `repo:NewGraphEnvironment/link is:issue is:open "lake rearing"` returns 3. One of them, link#20 (literature evidence for habitat eligibility), says "lake rearing" twice in its body. The measurement this sentence restates searched the token `lake_rearing` (findings.md:55), which returns 0.
  - Why it matters: the conclusion stands. No link code calls `frs_habitat_species()`, and link#20 is a literature search unrelated to the wide path. But the sentence widens a token search into a phrase claim that a reader who repeats the search will find false.
  - Suggested fix: "No link open issue or PR names `lake_rearing`", or "...names `frs_habitat_species()`".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (compression adds a claim that was never measured)

## The walk: every fact-stating sentence the diff adds to backlog.md, task_plan.md and findings.md

All checked on 2026-12-05 against `origin/main` 777c0f7 (v0.60.1), HEAD 8f85008f, and GitHub as it reads now.

| claim | where | verdict | source |
|---|---|---|---|
| Verified line: 30 open issues, unplaced #362 and #365, 777c0f7 at v0.60.1 | backlog | holds | frozen set = open list minus #370; `DESCRIPTION` at 777c0f7 is 0.60.1 |
| Verified line: link's call sites and required-internals list read | backlog | holds | link `R/lnk_preflight_fresh.R` defines `.lnk_fresh_required_internal_formals()` |
| move 10 "(6 issues)" | backlog row 10 | holds | batch 11 has 5, batch 15 has 1 |
| move 14 row: #370, batch 16, 1 issue, A, waits on 5, 8, 10 and 12, opus | backlog row 14 | holds | `backlog_moves.sh list` |
| "Move 14 edits `R/utils.R`, `R/frs_habitat.R`, `_pkgdown.yml` and `CLAUDE.md`, so it runs after every open lane A move" | Lanes sentence | holds | batch 16 Touches; open lane A moves are 5, 8, 10 and 12 |
| Order 11: five members, count 5, gate and why-here cells | backlog | holds | #355 members table |
| Order 16: "exporting edits the files moves 5, 8, 10 and 12 edit" | backlog | holds | `lanes`: CLASH 5/8/10/12 with 14 |
| batch 11 Touches gains predicates | backlog | holds | the diff |
| "Five defects", #362's rule, "read on `origin/main` at 777c0f7" | batch 11 | holds | `R/frs_habitat.R:1252-1255` |
| lakes and reservoirs of at least 2 ha; 13.3 km to 37.4 km on Byman-Ailport | batch 11, #355, task_plan, findings | holds | move 11 archive `findings.md:54`; #362 body |
| "no link code calls `frs_habitat_species()`" | batch 11, #355, task_plan, findings | holds | org code search: fresh code plus memory notes, no call |
| `build_wb_pred()` inside `frs_habitat_predicates()`; `.frs_waterbody_tables()` and `.frs_rule_ha_min()` in `R/utils.R` | batch 11, #355, findings | holds | `R/frs_habitat_predicates.R:293`; `R/utils.R:336`, `:673` |
| batch 16: the four internals and their files | backlog, #370, task_plan, findings | holds | `R/frs_habitat.R:1567`; `R/utils.R:232`, `:2242`; `R/frs_habitat_predicates.R:389` |
| link's four call sites match `link_internals.R` | backlog, #370, findings | holds | link code search: the four files plus the preflight |
| "#329's second part"; "move 9 did not touch" `R/`, `NAMESPACE`, `man/`, `_pkgdown.yml` | backlog, #370 | holds | #365 body; PR #368 changes none of those paths |
| `frs_habitat_connect()` exported | backlog, #370, findings | holds | `NAMESPACE:26` |
| `link_tests.R` compares `frs_link_internals` entry by entry | backlog, #370, task_plan, findings, review-plan (lines 130-147) | holds | `setdiff()` both ways at 777c0f7 lines 130-147 |
| "No link open issue or pull request names this work" (getFromNamespace, fresh internals) | backlog, #370 | holds | search: 0 issues, 0 PRs each |
| waits reason: all four edit `CLAUDE.md`, 5 and 10 edit `R/utils.R`, only 10 of the four also edits `R/frs_habitat.R`, 8 edits `_pkgdown.yml` | backlog, #370 | holds | Touches lines per move |
| carry line `- [ ] Carried by move 14, #370`; no `#9001` left | backlog | holds | grep; `next` prints `/planning-init #322` |
| `## Backlog edits` diff, with #9001 read as #370, equals HEAD's backlog.md | findings | holds | patched onto 777c0f7's file, then `cmp` |
| "Sweep: 1 moves, 1 batches, 0 closures, 30/30 placed" | task_plan:7 | holds | |
| #362 is the same call as #330; its body says one change can close both | task_plan | holds | #362 body |
| #362 found while move 11 was built, and move 11 is done | task_plan | holds | row 11 ticked |
| move 10 fits #365 by files (three named) | task_plan | holds (a partial list) | batch 11 ∩ batch 16 |
| `link-tests` runs on every pull request | task_plan | holds | `on: pull_request:` with no `paths:` |
| #365 split from move 9 (#354), which is done | task_plan | holds | row 9; #354 closed |
| three planned `man/` files | task_plan | holds | batch 16 Touches |
| move 14's umbrella has no label, like move 9's | task_plan, findings | holds | #370 and #354 labels empty |
| renaming `.frs_sql_num()` reaches ten more `R/` files | task_plan | holds | 11 files call it, `R/utils.R` included |
| "the PR that added an export there would fail the internals check" | task_plan | holds | `link_tests.R:236-244` |
| batch 11's Touches change: "Its only new pair is with move 14" | task_plan | holds | no other open batch names predicates |
| #355 edits listed as four | task_plan:24 | **false** (five) | GraphQL edit history (finding 1) |
| the Plan review ran before the baseline | task_plan | holds | review-plan.md is in a309288a |
| no closures; #105 and #246 options; #41 stays, spyda 404 | task_plan, findings | holds | Singles; `gh api repos/.../spyda` gives 404 |
| fwapg waits still open | task_plan, findings | holds | fwapg#36 and fwapg#60 open |
| move 10: lane A, waits on 5 and 9, opus (unchanged) | task_plan | holds | row 10 |
| "no test calls `frs_habitat_species()`" | task_plan, batch 11, #355, findings | holds | only a comment in `helper-test_names.R:40` |
| "No link open issue or PR names lake rearing" | task_plan:41 | **false** | link#20 (finding 2) |
| headless `—` for batches 11 and 16 | task_plan | holds | Order rows |
| ranked 1: moves 8, 10, 12 and 14 wait on move 5; PR #360 merged | task_plan | holds | rows; PR #360 merged 2026-12-04 |
| ranked 2: three members reach code link calls | task_plan | holds | batch 11 text |
| ranked 3: move 8 is next once 5 and 10 are ticked | task_plan | holds | row 8 waits on 1, 3, 5, 10; 1 and 3 ticked |
| the four `LANES-NEW` pairs; no waits change; free beside 13 (lane D) | task_plan, findings | holds | `lanes` over HEAD |
| placed count: 14 + 5 + 5 + 5 + 1 = 30, member lists | task_plan | holds | batches 2, 8, 11, 13, 14, 15 and 16; Singles; Tracks |
| none closed or transferred | task_plan | holds | frozen set ⊆ open list |
| #218 closed by PR #360 | task_plan | holds | PR #360 closing refs |
| Phase 1 list of the diff's edits | task_plan:88 | **false** (omits batch 11 Touches) | the diff (finding 1) |
| Phase 2 member lists; #9001 replacements | task_plan | holds | live bodies; grep |
| Phase 3: no row waits on a PR | task_plan | holds | waits-on column |
| commit subject "Backlog pass: 1 move, 1 batch, 0 closures" | task_plan | holds | be962f17 |
| unplaced: #362, #365, #369 only | findings | holds | `unplaced` now prints only #369 |
| #362's premise code quoted | findings | holds | `R/frs_habitat.R:1252-1255` |
| link's open work: 0 hits for getFromNamespace, fresh internals, `lake_rearing` | findings | holds | search |
| move 5 claimed; one open PR, #348, which edits the rules YAML only and clashes with no batch | findings | holds | `in-flight` label and comment on #322; PR #348 files |
| `research_check.sh` flagged nothing | findings | holds | rerun: every line OK |
| coverage; member-list probes | findings | holds | `unplaced`; body tables |
| Plan review: ten findings, no blocker | findings | holds | review-plan.md |
| #355 body intro: "the changes are" five | findings:116 | holds | edit history diff |
| #355 live body = findings draft; #370 live body = draft | findings | holds | diff, blank lines ignored |
| #355: "move 10 of `planning/backlog.md` (#338)" | findings (body) | holds | 52bae2c2, from the #338 sweep, adds row 10 |
| #349 examples read the CSV in `R/frs_cluster.R` and `R/frs_habitat.R` | findings (body) | holds | roxygen lines 119, 859, 1184, 1366 |
| issue titles in both members tables | findings (bodies) | holds | `gh issue view` |
| link has open `range_mode` work | backlog, #355 | holds | 3 open link issues |
| parser: 7 cells a row, carry lines well formed | backlog | holds | `list`, `lanes`, `next` run clean |
| private information | all added text | none found | no host, tunnel, port or private repo; the resume path is the accepted precedent |

index, diff and changed files read from file
