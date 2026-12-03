# Progress — Backlog move 3: frs_habitat() job plumbing and the frs_db_query read path (#320)

## Session 2026-12-02

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `320-backlog-move-3-frs-habitat-job-plumbing` off origin/main
- Scaffolded PWF baseline from issue #320 with the drafted phases
- Next: parked 2026-12-02; paste the block under ## Phase 1, 2026-12-03

- Completed: #311 (`frs_fwapg_conn()` and the three `data-raw/` `FRESH_PG*` connects unset `PGHOSTADDR` / `PGSERVICE`), #310 (`fresh.schema_working` through `.frs_working()`, spec-carried names in both job bodies, `local_frs_test_schema()`, guard extension), #312 (`frs_habitat(conn_args =)`), CLAUDE.md.
- Tests: `test-frs_habitat*` 368 pass / 1 skip (the parallel case, which passed from a temporary-library install); the touched files green; lint per file adds only `object_usage_linter` rows from lintr reading the installed 0.57.1.
- Commits: 14082ebf, 51579288, 05833a33, and the docs/lint commit after them.
- Next: Phase 2 (#244, #21, #30, vignette).

## Phase 2, 2026-12-03

- Completed: #244 (`.frs_db_get()`, equality-tested), #21 (`params`), #30 (`drop_zm = TRUE`, fetchers forward it), vignette (bound bbox, live-checked on bcfishpass).
- Tests: network_features 304 pass (bcfishpass live file included); `test-frs_db_query.R` 40 pass. Lint: only installed-package `object_usage` rows and one pre-existing live-file lint whose line text moved.
- Commits: bf6b88e1, 25c15d27, 0cbdc495, and the lint commit after them.
- Next: Phase 3 (link check, NEWS).

## Phase 3 and validation, 2026-12-03

- Completed: link reach diff (15 changed functions reachable; link passes `to` explicitly, calls no reader whose geometry changed, the four `getFromNamespace()` internals keep their formals); link's suite against fresh main and this branch, each from its own temporary library: 1702 tests, 0 failed, 11 skipped, 7470 passed on both, every per-test status and pass count identical; NEWS.
- Validation: full suite (main 0 failed, 6 skipped; branch 0 failed after round 1's fix, 7 skipped, the extra one the designed `workers = 2` skip); `R CMD check --no-tests` 0 errors, warnings and notes on both; `/code-check branch` 3 rounds, ended clean (`review-verdict.md`).
- Commits: c794a883, 891d6c77, 7b30be0c, ee8108cb.
- The headless run stopped on its budget here; a second session ran `/planning-archive` and `/gh-pr-push`.

The parked resume instruction (local checkout paths and commands) was dropped at the archive; the run it started is recorded above.
