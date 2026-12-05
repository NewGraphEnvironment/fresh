# Code check, round 2: Backlog sweep 2026-12-05 (#369)

## Checklist read

- code-check-infra.md: in full.
- code-check.md: the prose of all fourteen H3s under `## Mechanisms` (table rows skipped), plus "Documentation Staleness". No other heading names a tool, shape or pattern this diff uses (markdown planning files and two issue bodies only).
- code-check-r.md: 0 headings read; none names a tool, shape or pattern the diff uses (no R code changed).
- code-check-shell.md: 0 headings read; no shell, sed, git or `gh` code is changed.
- code-check-spatial.md: 0 headings read; no spatial code is changed.

## Round 1 fixes

Both landed everywhere the fact is stated, and the new wording is true:

1. "moves 5 and 10 edit `R/utils.R`, move 10 also edits `R/frs_habitat.R`": present in `planning/backlog.md` (batch 16), `findings.md` (the backlog edit and #370's draft body) and #370's live body. Batch 2's Touches holds `R/utils.R` and not `R/frs_habitat.R`; batches 11 and 15 hold both. The draft bodies in `findings.md` are byte-identical (blank lines aside) to #355's and #370's live bodies.
2. "Five defects": `planning/backlog.md` batch 11 and `findings.md`'s backlog edit; batch 11 has five members (#352, #349, #330, #362, #351), matching Order row 11 (5) and #355's live members table. #355's body states no count. `task_plan.md` carries no count of batch 11's defects.

## Other checks run (all held)

- `backlog_moves.sh list`, `next`, `free`, `lanes` parse the file (rc 0); every row has 7 cells; `lanes` prints exactly the four `CLASH … 14` pairs the plan names. `unplaced` over all open issues prints only #369.
- The four internals are defined where batch 16 says on `origin/main` (`R/frs_habitat.R:1567`, `R/utils.R:232` and `:2242`, `R/frs_habitat_predicates.R:389`); `frs_link_internals`, `.github/scripts/link_tests.R`, `test-link_contract.R`, `man/frs_habitat_connect.Rd` exist; link's `getFromNamespace()` calls in its `R/` are the four files plus its preflight.
- #362's premise (the `frs_classify()` call at `R/frs_habitat.R:1252-1255`), `build_wb_pred()` inside `frs_habitat_predicates()`, `.frs_waterbody_tables()` and `.frs_rule_ha_min()` in `R/utils.R`, the bundled rules YAML, and no test calling `frs_habitat_species()`: all true.
- Placed count adds to 30 and matches the frozen set; one open PR (#348), touching only `inst/extdata/parameters_habitat_rules.yaml`; PR #360 merged and closed #218 (accepted tradeoff).
- No private host, port, path beyond the accepted resume-block precedent, or private repo in the added text.

## Findings

- **[severity: fragile]** planning/active/task_plan.md:19 — "Renaming an internal would reach about eleven more `R/` files, all owned by moves 5, 8 and 10." The "all owned" half is false on `origin/main`. Only `.frs_sql_num()` reaches about eleven files (`git grep -l '.frs_sql_num('` over `R/`: eleven, its definition included); the other three reach one or two. Of the ten files besides `R/utils.R`, five (`R/frs_channel_width.R`, `R/frs_order_child.R`, `R/frs_point_match.R`, `R/frs_point_snap.R`, `R/frs_watershed_at_measure.R`) are in no open move's Touches line. The decision it supports (exports as new functions beside the internals) still stands on its other ground, a narrow PR and an unchanged contract test, but the record states a lane reason that is not true, and a move 14 planner reading it would think a rename collides only with lane A moves.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/active/task_plan.md:17 — "Batch 16's Touches names two planned `man/` files (`man/frs_habitat_models.Rd`, `man/frs_near_river_specs.Rd`)". Batch 16's Touches in `planning/backlog.md`, #370's live body and the plan's own report section all name three: `man/frs_sql_num.Rd` was added after Plan review finding 3 (`review-plan.md:14`), and this decision bullet was not updated. A stale count in the plan's decisions, disagreeing with the file and the umbrella.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

index, diff and changed files read from file
