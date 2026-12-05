## Outcome

The 2026-12-05 backlog sweep, built from its parked plan after the coordinator's plan gate. It placed the two issues filed since the last pass. #362 joins batch 11 in move 10 (#355): it is the same `frs_habitat_species()` lake rearing call as #330, so one change and one new test cover both. #355's body was edited in place, in five places. #365 gets move 14 (#370, batch 16): an exported API for the four internals link reaches through `getFromNamespace()`. Each export is planned as a new function beside its internal, so the contract test keeps passing. Move 14 runs last in lane A, waiting on moves 5, 8, 10 and 12, because it shares files with each. All 30 of the frozen set are placed, nothing was closed, and step 5's re-list at the go found no change since the report.

`/code-check branch` ran five rounds and ended clean, with no defect found inside a previous round's fix (`review-verdict.md`). Its nine findings were all in prose, and all one mechanism: a count, a member list, a "move X edits Y" or a recorded measurement written once and not re-derived when the list it summarised changed. Two of the false sentences had already been published: the reason move 14 waits on move 5 (in #370's body as well as `backlog.md`), and batch 11's defect count.

Closed by: the pull request for branch 369-backlog-sweep-2026-12-05
