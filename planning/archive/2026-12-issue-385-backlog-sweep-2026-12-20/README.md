## Outcome

Backlog pass of 2026-12-20, run as planned work for #385: 0 new moves, 0 new batches, 0 closures, all 29 frozen issues placed. #384 joins move 10 (#355) in batch 11, with a done-when that keeps the present SQL unless `AS MATERIALIZED` wins on the largest input; #382 closed when PR #383 merged during the park and moved to `## Closed and transferred`. Moves 8, 12 and 14 stop waiting on moves they only share files with, so `free` gives moves 5, 8, 12 and 14. Batch 2's and batch 16's Touches lines grow, and the bodies of #355, #357 and #370 were edited to match the file. Move 5's `in-flight` claim still looks stranded: no branch on origin, no open pull request, no worktree on this Mac. The review found that carried prose about link had gone stale. link's `range_mode` work had closed, and the sentence was cut. link now reaches three fresh internals through `getFromNamespace()`, not four: link PR #599 moved `.frs_run_connectivity()` to `frs_habitat_connect()` on 2026-12-11. Batch 16 and #370 now say so, and leave to move 14's plan whether the stale entry leaves `tests/testthat/link_internals.R`. `CLAUDE.md`, #365's body and two tests still name the fourth.

## Measurement

- Frozen set 29; at the go 28 open (`GO-CLOSED: #382`), nothing new. Coverage: 29 of 29 placed (#385 exempt).
- `lanes`: the same pairs as `main`, longer file lists for moves 5-10 and 5-14 only; `free` went from move 5 alone to moves 5, 8, 12 and 14.
- #384's statement, read from seven captured plans: 713 to 1,408 runs per spawning segment, 0.8 to 1.2 ms each, 0.7 to 1.7 s in all (`findings.md`).
- `/code-check branch`: 5 rounds, ended on enumeration (88 sentences in round 3, 33 in round 4, 46 in round 5). Rounds 2 and 4 each found a defect inside the previous round's fix; two sentences were cut rather than reworded.

Closed by: the pull request for branch 385-backlog-sweep-2026-12-20
