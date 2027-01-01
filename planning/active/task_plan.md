# Task: frs_barriers_minimal(tolerance = 0) deletes both of two barriers at one position (#432)

`frs_barriers_minimal()` accepts `tolerance = 0`. There `FWA_Upstream()` (measure form)
counts a position as upstream of itself, since its same-line test is
`measure_b >= measure_a + tolerance`. Two rows at one position are then each upstream of
the other, and the single `DELETE` removes both. Access above them is no longer blocked.

Batch 30 of `planning/backlog.md` is the source of this plan and of its "Done when".

## Decided at the gate

No plan gate was held in a pane; these are mechanism, settled by the backlog sweep of
2027-01-01 (in batch 30 and the issue body) or while drafting and reviewing this plan.

- At `tolerance = 0`, rows at one position are not compared with each other, so none of them
  removes another (a barrier downstream still removes them). 0 is not refused, and no tie-break drops a row (sweep).
- The `DELETE` for a tolerance above 0 keeps its text, byte for byte, and a test pins it
  (sweep).
- "One position" is one `blue_line_key` and one `downstream_route_measure`, whatever the
  codes. Keyed on the measure alone it would keep a tributary barrier above a mainstem one;
  keyed on the codes too it would still delete two rows at one vertex with different local
  codes (drafting).
- The clause is `AND (b.blue_line_key = a.blue_line_key AND b.downstream_route_measure =
  a.downstream_route_measure) IS NOT TRUE`, so a row with a NULL key or measure is compared
  as it is today (drafting).
- The condition is `tolerance == 0`. A positive tolerance too small to move the measure it
  is added to acts as 0 inside the function; the help says so and says to pass 0 (sweep).
- Identical rows are still both deleted at any tolerance above 0 where the watershed code sorts
  above the local code and is not under it. That is #435's, not this issue's (sweep).

## How this fits with #435

#435 edits the same function: it replaces the one `DELETE` with a loop in which, on one
line, only a row with a lower measure is below another. That keeps rows at one position at
any tolerance, so it contains this issue's rule.

Order: **#435's measuring first** (the owner's order), **then this PR, then #435's fix.**
This change is small and leaves the statement above 0 as it is, so it does not move what
#435 measures. #435's fix then takes this branch in by merging `origin/main`: the clause and
the pinned-statement test go with the old statement, and the `tolerance = 0` live tests and
help sentences stay and must pass. If #435's fix should merge first, this issue adds no
clause: only those tests and the help.

## Running anything against a database

**Every step marked (database) waits until the shared local database is free.** link's
province-wide run holds it; the coordinator says when it is done. Until then run no test,
probe or suite that connects: for a run of this issue's test file alone, point `PG*` at a
closed port inside R (`Sys.setenv(PGHOST = "localhost", PGPORT = "1")`) before loading, so
its live tests skip. A wider run is not held off by that: some test files connect through
`FRESH_PG*` or their own settings.

Once it is free, name the local fwapg inside R with `Sys.setenv()` before any connect (a
shell export can be overridden; `CLAUDE.md`, "Testing on alternate hosts"), and check which
server answered before creating a table.

## Phase 1: tests, and the tie to #435

- [x] Re-read #432 and #435, then add one line to both bodies under their decisions: the
      order above, and that the second to merge keeps rows at one position from
      removing each other at tolerance 0. Edit the bodies; add no comment.
- [x] Mocked tests in `tests/testthat/test-frs_barriers_minimal.R`: `expect_identical()` on
      the whole `DELETE` at tolerance 1, 5 and 0.001, the text taken from today's code (they
      pass today); and the exact clause at 0.
- [x] Live tests at `tolerance = 0` in the same file, each on a per-run table
      (`frs_test_tbl()`, `to =` passed by name), connected with `frs_db_conn()`, with literal
      codes, so no FWA rows are read. Rows as (blue line, measure, watershed code, local
      code), the pair being two of (1, 1000, `100`, `100`):
      - the pair and a third at 1400 m: the pair stays, the third goes;
      - the pair and a third at 600 m: only the lowest stays;
      - the pair and (2, 1000, `100.300000`, `100.300000`): the pair stays, the tributary
        row goes;
      - (1, 1000, `100`, `100.200000`) and (1, 1000, `100`, `100.300000`): both stay;
      - three identical rows: all three stay.
- [ ] (database) See the live tests fail on today's code. The second case is the one that
      passes today.

## Phase 2: the fix

- [x] `R/frs_barriers_minimal.R`: one `%s` directly after `b.ctid <> a.ctid`, given the
      clause (starting with its own newline) when `tolerance == 0` and `""` otherwise.
- [x] `@param tolerance`: at 0, rows at one position are not compared with each other, so none
      removes another, whatever their codes, and a barrier downstream still removes them; a tolerance too small to move the measure it is added
      to (1e-12 at 1,000,000 m) acts as 0 inside the function, so pass 0.
      `devtools::document()`.
- [x] No `NEWS.md` line and no version change: batch 30 leaves NEWS to `/gh-pr-merge`.
- [x] Mocked tests pass.
- [ ] (database) The file's tests pass. Restore each fault and see a test fail: no clause;
      the clause at every tolerance (the pinned text); `blue_line_key` dropped from it (the
      tributary case); the codes added to it (the two-local-codes case); `NOT (...)` for
      `(...) IS NOT TRUE` (the pinned clause).

## Phase 3: checks, then the PR

- [ ] (database) link's suite at its `origin/main`, against fresh `origin/main` and against
      the branch, with `.github/scripts/link_tests.R` `run` and `compare`: two scratch
      clones of link set up as `.github/workflows/link-tests.yaml` does, each fresh in its
      own scratch library, on the local fwapg. link's live tests use schemas of fixed names,
      so read the errors before the counts: a collision with another run is not a failure of
      the branch. This is a regression check only, since none of link's tests reads the
      reduced table; the pinned text is the proof.
- [ ] (database) fresh's whole suite on the local fwapg: no failure, and the skip count
      matches `origin/main`'s.
- [x] `lintr` on the two changed files adds no lint against `origin/main`;
      `pkgdown::check_pkgdown()` passes.
- [ ] Before the PR, fetch and check whether #435's fix is on `origin/main`; if so, follow
      "How this fits with #435". The PR body says it merges after #435's measuring is
      reported and before #435's fix, and carries `Bump: patch`.

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion
