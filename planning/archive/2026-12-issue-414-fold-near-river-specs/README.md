## Outcome

Folded the internal `.frs_near_river_specs()` into its export `frs_near_river_specs()`, which now checks `models` and holds the code; the one caller in `frs_habitat_classify()` calls the export, and the `CLAUDE.md` paragraph on what link and the knowledge package take by name is set right. The knowledge package has called the export since its v0.23.4, and link v0.115.1 or later calls it too; the takers were re-read on both default branches before anything was removed. The removed comparison of the export with the internal is replaced by literal answers over species and model sets, so the test still fails if the body drops its ordering, a stage or the inherited pair. The NEWS entry is marked Breaking and sits under a new development heading, since 0.67.0 is released. Learned: a mutation probe showed the new literal test does not catch dropping `unique(models)`, since the frame de-duplicates its rows anyway, which the old comparison could not catch either.

## Measurement

- Full suite against the local database: FAIL 0, WARN 0, SKIP 10, PASS 3999 (skips: no `bcfishpass` schema, and fwapg migration gates not set).
- link's suite, link at v0.120.0, against fresh `main` and against the branch, each from its own library: 1894 tests each, 0 failing, 12 skipped each, no regression. Which of link's database-needing tests ran and which skipped was not checked, so the by-hand database check rests on the skips being identical on both sides.
- `R CMD check`: 0 errors, 0 warnings, 0 notes. Lint on the touched files matches `main` by file, linter and source line, bar one hit lintr raises only because it resolves against an older installed fresh.
- Code-check over the branch: three rounds, each clean, none inside a fix; round 2's probe found no difference between the old internal and the export over a species and models grid.

## Owed

- Mark batch 27 (carried by move 21) of `planning/backlog.md` done by hand if the merge's bookkeeping leaves it unticked.

Closed by: the pull request for branch 414-fold-frs-near-river-specs-into-its-expor
