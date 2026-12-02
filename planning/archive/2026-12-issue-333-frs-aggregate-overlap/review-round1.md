# Code check, round 1: `git diff 749e141...HEAD` (#333)

## Checklist read

- code-check-infra.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms`, table rows skipped. That is "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "A fix lands in one of two callers that share a harness", "Restore the bug and prove the guard fires", "A shared working tree, and what generators leave in it", "A wrapper's exit is not the work", "Zero-length, empty, and unset are three different things", "The probe is broken before the world is" and "Written data outlives the fix". The later Mechanisms headings and the stand-alone rules were read from the index only.
- code-check-r.md: 7 headings read: "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "A database driver's value is not a base R type — and it fails twice", "`expect_gt()` and friends take no `info` argument", "testthat counts an uncaught error under `error`, not `failed`", "A `skip_if_not()` skips only its own `test_that()` block", "`sprintf("%g", x)` writes `Inf` and `NA` into SQL as bare words, which Postgres reads as column names" and "Verify a float-formatting fix in its consumer, not through `as.numeric()`". All other headings were left unread because they name tools this diff does not use.
- code-check-spatial.md: 1 heading read: "FWA `upstream_route_measure` misses the next segment's start". All other headings were left unread.
- code-check-shell.md: no heading read. The diff contains no shell code.

## What was checked, with results

- **link's call.** On link `origin/main` (f0b02ad7), `lnk_aggregate()` resolves `ref_lfid` with the same LATERAL. The table, the `>=` / `<` range, `ORDER BY s.downstream_route_measure DESC, s.linear_feature_id` and `LIMIT 1` all match. It adds no localcode or 999 filter, and its points carry `integer` blue line keys and `double precision` measures. So fresh's single `ref` row is always the row link's `where` names, and link's output cannot change. `ref` is `s.*`, so the `ref.wscode_ltree` / `ref.localcode_ltree` / `ref.linear_feature_id` columns link uses are still there. The ordering ends on `linear_feature_id`, which is unique, so the pick is deterministic.
- **Restoring the defect.** In a detached worktree, the 749e141 `R/frs_aggregate.R` was put back and the branch's test file run against the local fwapg. 3 blocks failed: the SQL-shape tests (2 and 6 failures) and the live overlap test (4 failures, the upstream and downstream n and m). On the branch, both `test-frs_aggregate.R` (41 passes) and `test-test_table_names.R` (30 passes) ran with 0 failed, 0 errors and 0 skipped. The worktree was removed afterwards.
- **The planning notes, checked by SQL.** ADMS has 11,520 segment starts. All of them now resolve to their own segment (0 exceptions), 3,693 of them lie in two segments, and 9 sit at the start of an unmapped segment that a mapped one overlaps. These numbers match findings.md.
- **Other range joins on FWA measures.** The same join also appears in `R/frs_break.R:490-494` and in `.frs_enrich_breaks()` at `R/frs_habitat.R:1056-1061`. Neither aggregates, so a double match there does not double a sum: one is an `IN` subquery, the other an `UPDATE ... FROM`, which picks an arbitrary row. Neither is in this diff, so neither is reported as a finding.

## Findings

- **[severity: security]** planning/active/task_plan.md:46 — The Phase 4 line names a specific host and that host's local R environment file, and says what the file points at. fresh is PUBLIC (`gh repo view`), and `planning/` is committed, so this publishes our machine setup. The repo's CLAUDE.md rules keep host names and local env files out of a public repo's code, commits and `planning/`. Restate it as the general condition: set the five `PG*` vars with `Sys.setenv()`, because a user `.Renviron` overrides the shell. Do this before the archive commit, because the archive keeps the text permanently.
  - **Rule:** none

- **[severity: fragile]** R/frs_aggregate.R:35-36 (and man/frs_aggregate.Rd:65-66) — The new `@details` says FWA segments "can overlap by a fraction of a millimetre". The measurements say otherwise.
  - Province-wide on the local fwapg (246 watershed groups), measured with the same pair predicate as findings.md: 1,563,719 overlapping pairs, the largest 9.27 mm, and 68,524 of them 1 mm or more (none reach 1 cm).
  - The branch's own sample, ADMS + BULK, already has 766 pairs between 1 and 4.1 mm.
  - planning/active/task_plan.md:11 says "On the local fwapg every overlap is float noise, under 4 mm". That is a property of the two-group sample stated for the whole provincial database, and even the sample reaches 4.1 mm.
  - planning/active/findings.md:44 ("Every overlap is float noise under 4.2 mm") is true only of the ADMS + BULK table above it.
  - The code is right whatever the overlap size, because it takes the highest start. But the shipped help page understates by an order of magnitude how far from a segment's start a point can sit and still lie in two segments. Suggested wording: "by up to about a centimetre".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check-spatial.md "FWA `upstream_route_measure` misses the next segment's start"

No bug found in the SQL change or the tests.

index, diff and changed files read from file
