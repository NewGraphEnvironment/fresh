# Plan review of #415 (2026-12-27)

Blockers raised: 0
Owner forks: 0

A read-only review of `task_plan.md` against the issue, batch 26 of `planning/backlog.md` and the code. It did not run `frs_habitat()` or any `docker compose` command.

## Confirmed by the review

- `label = "blocked"` matches the `label_block` default, and a source with no label never blocks. No `where` is needed, and the scratch schema option reaches every table.
- A second run replaces: the streams table is rebuilt, and the group's habitat rows are deleted and reinserted in one transaction.
- Both named falls separate a labelled run from an unlabelled one for `BT` (no vertex at 25 % or more below them). They do not for `CH`, `CO` or `SK`.

## Findings and verdicts

1. **Gap: "Connect from QGIS" cannot take the same schema list**, since QGIS shows tables, by default spatial ones. Probed: `hydrosheds.hybas_lev12_v1c` and `usgs.wbdhu12` have 0 rows, `postgisftw` and `psf` hold no spatial table, `working.falls` has no geometry. The one spatial table in `fwapg` on the local database (`pcic_qa_outlets`) is named nowhere in either fwapg's `db/` or load scripts. **Folded** into Phase 2.
2. **Gap: the schema list cannot tell a finished load from a stopped one**, since `db/schema.sql` creates fwapg's schemas before any data. `working` is made in stage 3, after the data load. **Folded**: the README says so.
3. **Gap: the README does not mention `working.crossings`**, which stage 3 also loads. **Declined**: an omission, not a statement a reader follows and fails on, and outside the issue. The PR body names it.
4. **Acceptance: "returns its one-row summary" is not observable**, since the value is invisible. **Folded**: evaluate the block one expression at a time and assert on the `frs_habitat()` value.
5. **Acceptance: the falls check needs a fixed query and a positive control.** **Folded.**
6. **Acceptance: the schema check was a grep read by eye.** **Folded**: a set difference, shown to report the three wrong names on the README as it stands.
7. **Ordering: labelled runs before the unlabelled one**, a snapshot of `working`, and a rerun if the block changes. **Folded.**
8. **Assumption: `load_all()` leaves the added `library(fresh)` untested.** **Folded, by another route**: the branch is installed into a scratch library, which tests that line and leaves the user library alone.
9. **Assumption: the local database is an older build than the current loader makes.** **Folded**: the PR says so, and that schema names were checked from source and not on a fresh load.

## Files the plan names

docker/README.md
docker/load.sh
inst/extdata/falls.csv
inst/extdata/parameters_fresh.csv
R/frs_habitat.R
R/frs_habitat_classify.R
R/frs_network_segment.R
