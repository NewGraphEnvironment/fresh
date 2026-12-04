# Code-check round 2 (#322), branch head 173c3773

## Checklist read

- code-check-infra.md: in full.
- code-check-r.md: 5 headings read ("A database driver's value is not a base R type — and it fails twice", "`tryCatch()` nests its handlers, so a `stop()` in one is caught by a later one", "A `data-raw/` script must load the source tree, not the installed package", "A `function(...)` mock hides arguments the real callee no longer accepts", "An `information_schema` lookup by the literal table name misses what Postgres resolves"); 131 not read.
- code-check-shell.md: 0 headings read (the diff has no shell); 77 not read.
- code-check-spatial.md: 0 headings read (no sf/terra/GDAL in the diff); 101 not read.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows skipped); 25 other headings not read.
- index, diff and changed files read from file.

## Round 1 fixes re-checked

1. Audit counts: every count in `data-raw/habitat_key_audit_322.R` is now `::double precision` or `::int`; the only remaining `bigint` values are the `oid` columns, compared integer64-to-integer64 with `==`, which bit64's Ops handles. Holds.
2. Cost script: each A arm calls `.frs_unique_key_ensure()` before `t0`, and the warm-up built the key before the first A. Holds.
3. Invariant wording: CLAUDE.md, the `.frs_unique_key_cols()` roxygen and the research note all now say "within one parent and one value of the extra key columns". Checked against `.frs_persist_delete_sql()`'s `extra_subset` use in classify (species) and near_river (pairs). Holds.

link compatibility was re-read against link `origin/main` (fetched 2026-12-04): link drops `<schema>.streams_habitat` and `<schema>.streams_habitat_near_river` before classify, numbers its single-group working streams 1..n with a unique index on `id_segment`, and inserts into neither habitat table itself, so the new key is built on an empty table each run and none of link's later steps (overlay, order_child, connectivity: UPDATE only) can violate it.

## Findings

- **[severity: fragile]** R/utils.R:1620-1628 (`.frs_unique_key_ensure()`, step 5) — the success path of `CREATE UNIQUE INDEX IF NOT EXISTS` is never checked. The index name is derived from the table's *current* qualified name, but an index keeps its name when its table is renamed. So after `ALTER TABLE s.t RENAME TO t_bak` (keeping a backup before a rebuild) and a new `s.t`, the CREATE finds `t_uk_<md5('s.t')>` already present on `t_bak`, Postgres prints `NOTICE: relation ... already exists, skipping`, no error reaches the handler, and the function returns the key as if built. The new table carries no unique index, and every later write repeats the full duplicate count and the same silent skip, so the guarantee is gone for good while each call reports success.
  - Reproduced on a pg_temp table from a detached worktree of 173c3773: ensure on `pg_temp.k322r2_a` built the key; after renaming it and creating a fresh `pg_temp.k322r2_a`, ensure returned `c("linear_feature_id", "id_segment")`, `.frs_unique_indexes()` returned 0, and an INSERT of two identical keys was accepted (2 rows).
  - Fix shape: after the CREATE, re-read `.frs_unique_indexes(conn, to)` and `stop()` if it is still empty (or drop `IF NOT EXISTS`, so a name clash raises into the existing handler, which already re-reads).
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile]** CLAUDE.md:30 — this line now says link "numbers its working and persisted streams tables (`fresh.streams` among them) 1..n per group ... and keys them with `PRIMARY KEY (id_segment, watershed_group_code)`". That holds for link's persisted tables only (link `R/lnk_persist_init.R`). link's working `<schema>.streams` is keyed by `CREATE UNIQUE INDEX ... (id_segment)` alone (link `R/lnk_pipeline_prepare.R:977`, and `R/lnk_pipeline_break.R:296` after each break round). The research note this PR edits states it correctly ("with a unique index on `id_segment`"). CLAUDE.md is the file the next session reasons from, and this section is the keying rule, so the merged claim is one a future change would build on (for example, assuming link's working table already carries a key on the pair).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (compression adds a claim the source never made)

Nothing else found. Checked and clear: the habitat, near_river and to_streams keys against each writer's delete scope; `.frs_cols_of()` returning `character(0)` for a missing `to_streams` on a first run; the integer64 `n_dup` comparison (Ops.integer64 is registered once RPostgres loads bit64, and the refusal test exercises it); the race handler; the species dedupe against `species_params`/`sp_classify`; mutation-site occurrence indexes (the third `inherits(conn, "DBIConnection")` line in R/utils.R is the one inside `.frs_unique_key_ensure()`); the committed log files (summaries only, the per-table files are gitignored); and the research note's figures against the committed summaries (432 tables, 236 pairs, 0 rows with no match, 180 order rows with 0 out of order).
