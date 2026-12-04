# Code-check round 2: #361 backlog sweep (branch diff against origin/main)

## Checklist read

- code-check-infra.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows skipped). Outside Mechanisms none read (25 headings): none names a tool, shape or pattern a prose-only planning diff uses.
- code-check-r.md: no heading read (no R code, roxygen, tests or data-raw in the diff). All headings unread.
- code-check-shell.md: no heading read (the diff executes no shell). All headings unread.
- code-check-spatial.md: no heading read (no spatial code). All headings unread.

index, diff and changed files read from file

## What was checked, and how

| check | verdict | evidence |
|---|---|---|
| Cell counts of every table row in `planning/backlog.md` | holds | `awk -F'|'` over every `| ` line: all 30 rows (headers, separators, 13 Moves rows, 15 Order rows) have 7 cells; the changed Moves row and new Order row 15 included |
| Parser reads the file | holds | `backlog_moves.sh list` prints all 13 moves, move 10 as `11, 15: ... (5 issues)`; `next` prints `/planning-init #322`; `prwaits` prints nothing, rc 0 |
| `(5 issues)` = batch 11 + batch 15 members | holds | Order row 11 lists 4 (#352, #349, #330, #351), row 15 lists 1 (#353) |
| `### 15.` carry line and tick | holds | `tick 355` on a scratch copy: `TICKED move 10 (#355): batches 11, 15`, both carry lines ticked, nothing else changed. Every open move (5, 8, 9, 10, 11, 12, 13) ticks rc 0 on its own copy |
| #353 is placed, not only in provenance | holds | `unplaced` over the frozen set prints only #361. On copies: removing Order row 15 alone, or `### 15.` alone, still places #353; removing both makes `unplaced` print #353. So both placements are live and the `**Verified:**` mention is not what places it |
| Nothing else lost placement | holds | `unplaced` over the 37 frozen issues prints only #361 (the sweep's own issue, exempt); over the 39 live open issues, #361, #362, #365 (the latter two accepted) |
| `lanes` change | holds | diff of `lanes` on origin/main's file vs the branch's: only `CLASH 5 10` gains `research/id_segment_identity.md` |
| findings.md's planned diff equals the applied diff | holds | the `+`/`-` lines of the fenced diff in `findings.md` are byte-identical to `git diff origin/main...HEAD -- planning/backlog.md` |
| #355 edit changed only the intended parts | holds | GraphQL `userContentEdits`: the current revision equals the live body; a word diff against the prior revision (2026-12-04T01:36:38Z) shows only the opening clause (`and` moved, clause appended) and the appended `## Batch 15` section. Timeline `renamed` event: title from "...connectivity step and parameter reads" to "...connectivity step, parameter reads and the whole-group persist key" |
| Batch 15 members table title | holds | matches #353's live title verbatim; `members_check.sh --list` on the live body prints the four `11` rows and `#353	15` |
| task_plan.md placed-count lists | holds | 19 + 5 + 5 + 7 + 1 = 37 named, set-equal to the frozen set; the 5 singles match `## Singles` |
| Ticked boxes vs git log | holds | 1f62de07 carries `planning/backlog.md` with Phase 1's ticks; b53d6d58 carries Phases 2-3 ticks and round 1's file; the #355 edit landed 2026-12-04T15:25:50Z, after 1f62de07 (15:25:45Z), so the backlog was committed before the public edit, as Phase 1 asks |

## Findings

- **[severity: fragile]** planning/active/task_plan.md, `### Placed count`, the sentence "None was closed or transferred, and every open issue is placed by an open batch." — the universal quantifier is false per member: of the 37 issues the list just above it counts, only 19 are in batches; the 5 singles, the 5 track issues, the 7 umbrellas and #361 are placed by no batch. What holds is "every issue named in a batch is placed by an open batch" (checked: each of the 19 sits in an open batch section, #304 in open batch 14 as well as ticked batch 7). No parser reads this file and no run depends on it, but it is the record `/planning-archive` keeps, and the sentence was itself the rewording of an earlier false quantifier (review-plan.md item 10). Narrow it to the batch members.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

No other issue: the backlog file's structure, #353's placement, the #355 edit and the progress/ticked-box claims all match the repo state and the live issue.
