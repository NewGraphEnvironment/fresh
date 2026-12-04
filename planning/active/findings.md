# Findings — Backlog move 9: link guard (#354)

## Issue context

**If we do it:** a fresh pull request that would break link fails its own checks, and a change to an internal link calls fails a fresh test. **If we never do:** every merge needs link's suite run by hand, and a change link cannot survive is found at link's next pin bump.

This is move 9 of `planning/backlog.md` (#338). Run `/planning-init <this issue>`: its batches are the scope, one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 9, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` reads it as unplaced, and folds it into a move other than this one.

### Batch 10: Link guard

**Why here:** One oracle, link's own suite and its list of fresh internals. Together they automate the link check this repo's `CLAUDE.md` asks of every merge, which every later move would otherwise do by hand.

**Touches:** a new `tests/testthat/test-link_contract.R`, a new `.github/workflows/link-tests.yaml`

**To decide at the gate:**

- #328: the workflow lives in this repo, or in the shared workflows repo for other package pairs.
- #329: file its second part (export the four internals) as its own issue, or not. Exporting edits `R/`, `NAMESPACE`, `man/` and `_pkgdown.yml`, which this move does not touch.

link's list of internals, read 2026-12-03, names the same four as #329: `.frs_run_connectivity()`, `.frs_habitat_models()`, `.frs_near_river_specs()`, `.frs_sql_num()`. link's side of the pin has shipped. `CLAUDE.md` already names #328 and #329 as the automation, so it needs no edit here. Waits on nothing.

| issue | title |
|---|---|
| #329 | Pin the fresh internals link calls through getFromNamespace() in a contract test |
| #328 | Run link's tests against every fresh pull request |

## Exploration, 2026-12-03

- **link `main` at `3a0eadca`** (version 0.104.0) calls the four internals through `getFromNamespace()`: `R/lnk_pipeline_connect.R:101`, `R/lnk_config.R:410`, `R/lnk_discharge.R:412`, `R/lnk_persist_write.R:377`. Its `.lnk_fresh_required_internal_formals()` (`R/lnk_preflight_fresh.R`) lists exactly:
  - `.frs_run_connectivity`: conn, table, habitat, species, params, params_fresh, verbose
  - `.frs_habitat_models`: wsg_codes, params_method
  - `.frs_near_river_specs`: params, species, models
  - `.frs_sql_num`: x
- fresh `main` at `e3186ad7` (0.60.0) has those formals, in that order: `R/frs_habitat.R:1567`, `R/utils.R:2242`, `R/frs_habitat_predicates.R:389`, `R/utils.R:232`.
- link's `test-lnk_preflight_fresh.R` already asserts, exactly, that each listed internal's formals equal the installed fresh's, and a namespace walk asserts every `getFromNamespace()` call on fresh is a listed internal. So link's suite, run against a fresh PR, catches a changed signature by itself: the workflow is the cross-check that keeps fresh's static list and link's in step.
- link's `lnk_pipeline_connect()` ignores `.frs_run_connectivity()`'s return value (a bare call at line 102), so its shape matters only as "forwards and returns".
- link's database tests skip without one: `tests/testthat/setup.R`'s `skip_if_no_db()` skips on a failed connect, and `helper-fwapg.R` calls `skip_on_ci()`. A GitHub runner has no Postgres listening, so CI covers the mocked and unit tests, as #328 expects.
- link has 116 files under `tests/`. Its runtime dependencies from GitHub (`crate`, `gq`, `wet`, `fresh`) are all public repos, so the workflow needs no token.
- link's `Remotes:` pins `fresh@v0.58.0`, and `Imports:` floors `fresh (>= 0.58.0)`; fresh `main` is above the floor, so `load_all()` of link accepts either per-run fresh.
- fresh's existing tests of these internals (`test-utils.R`, `test-near_river_rules.R`, `test-frs_habitat.R`, `test-frs_bucket_connected.R`, `test-habitat_key_322.R`) test behaviour; none pins the formals or names link.
- `.Rbuildignore` already holds `^\.github$`, so a script under `.github/scripts/` does not ship.
- The `sync-link-rules` workflow shipped with no NEWS bullet: CI-only changes here carry none.

## Resume, 2026-12-04

- link `origin/main` moved to `b424bbdf` since the plan; its `.lnk_fresh_required_internal_formals()` still lists the same four internals with the same formals, and the four call sites are unchanged (`lnk_pipeline_connect()`, `.lnk_wsg_model()`, `.lnk_near_river_pairs()`, `.lnk_near_river_pair_sets()`).
- Members check (`members_check.sh --batch 10`): `FREE #329`, `FREE #328`.

## Contract test mutation proof (#329), 2026-12-04

Scratch worktree of the branch, each mutation applied alone to `R/`, `test-link_contract.R` run under `load_all()` in a fresh `callr` process, then reverted. Unmutated: FAIL 0, PASS 32. Count is tests with `failed > 0 | error`.

| mutation | failing tests |
|---|---|
| rename `.frs_run_connectivity()`'s `params_fresh` | 2 |
| rename `.frs_habitat_models()`'s `params_method` | 1 |
| rename `.frs_near_river_specs()`'s `models` | 1 |
| rename `.frs_sql_num()`'s `x` | 1 |
| reorder `.frs_habitat_models()`'s two formals | 2 |
| add a trailing optional formal to `.frs_sql_num()` | 1 |
| drop `verbose = verbose` from `.frs_run_connectivity()` | 1 |
| return numeric from `.frs_habitat_models()` | 1 |
| drop `distance_max` from `.frs_near_river_specs()` | 1 |
| return the bare `sprintf()` for `Inf` from `.frs_sql_num()` | 1 |

## Errors Encountered

| Error | Resolution |
|-------|------------|
