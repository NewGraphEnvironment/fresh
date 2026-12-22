# Move 14: an exported API for the internals link calls (#370, #365)

## Outcome

link takes three fresh internals with `getFromNamespace()`. Each now has an exported, documented form with the same arguments in the same order: `frs_habitat_models()`, `frs_near_river_specs()` and `frs_sql_num()`. The internals did not change, so link runs as before until it moves; its side is its own issue, and #387 retires the internals and their contract test after that. A fourth name, `.frs_run_connectivity`, was still on fresh's list although link had moved to `frs_habitat_connect()` on 2026-12-11; it is off, and its test sits beside the function it tests.

What was learned: the internals answer some bad input quietly. An unknown size model reads as channel width, and a 64-bit integer is written as its bits. The exports refuse both. The number formatter is exported rather than copied into link because link's delete matches numbers fresh stored through it, and a copy that drifted would leave old rows behind with no error.

## Measurement

- `test-link_contract.R` and its list are byte-identical to the branch point at the exports commit, 1d968c4f, and pass there: nothing link takes moved.
- 17 mutants of the exports, each in its own copy: 17 red, the unmutated copy green (table in `findings.md`).
- Full suite against a local fwapg: 977 tests, 0 failures, 6 skips; one more file needs a bcfishpass database and skips whole. `test-sql_baseline_323.R` passes, so no SQL text moved.
- `R CMD check`: Status OK, with the tests left to that run.
- The branch review found no code defect in four rounds. What it found was prose: sentences written from one case while the code acts on another set. The one with consequences was an example that selected a pair's rows by its two numbers and left out the measure, which as a delete would have removed another rule's rows.

Two of the plan's Phase 3 boxes are settled by the pull request itself, after this archive: the `link-tests` run and the pull request's body.

## Owed

- Write the released version into link's issue (its `fresh (>=)` floor and `Remotes:` tag) and into the retirement issue, once the release exists

Closed by: the pull request for branch 370-backlog-move-14-an-exported-api-for-the
