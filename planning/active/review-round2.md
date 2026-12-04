# Code-check review, round 2 (branch 356-backlog-move-11-vignettes-on-fresh-s-own, HEAD e17a3413)

## Checklist read

- code-check-infra.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows skipped). The 25 other headings were not read.
- code-check-r.md: 7 headings read:
  - "Postgres row order is never fixed unless the query fixes it, ..."
  - "`sort()` and `order()` collate by `LC_COLLATE`, ..."
  - "`tryCatch()` nests its handlers, ..."
  - "`on.exit()` at a script's top level never fires"
  - "`identical()` on two reader results tests the reader, not the file"
  - "A database driver's value is not a base R type — and it fails twice"
  - "A `data-raw/` script must load the source tree, not the installed package"

  The other headings were not read.
- code-check-spatial.md: no full section read. The diff's one spatial pattern, `st_intersection()` followed by `st_collection_extract()`, was already covered in round 1.
- code-check-shell.md: 0 headings read, since the diff has no shell code.

What was run, with no database touched and no worktree needed (nothing was patched):

- The vignette's `params-check` assertions, under `load_all()`. All six are TRUE.
- `vignette_rows_sort()` on every sf element of the committed bundles, with RPostgres (and so bit64) loaded, as in the scripts:
  - Every element is already in the order the sort gives.
  - `roads_other` and `highways` differ from the sorted copy only in row names. They are subsets of the sorted `roads`, so this is expected.
- Duplicate counts of the attribute and geometry-text sort keys in every bundle, at 7 and 15 digits and on exact WKB. Ties occur only in `bc` (27,929 exact duplicates: polygons that `ST_Simplify` collapsed). Its order is fixed by `ORDER BY bcboundary_id`.
- `agg$id` in the bundle: sorted, and unique.

Index, diff and changed files read from file.

## Clean

No issues found.

## Round 1 fixes checked

1. **The shown falls call** (`vignettes/subbasin-query.Rmd:78-80`):
   - The `list(table =, cols =)` spec passes through `frs_network()`'s normalisation unchanged (`R/frs_network.R:204-206`), so the named `cols` replace `frs_default_cols()`'s falls preset, the one that lists `falls_id`.
   - Every named column exists in `working.vignette_falls`: the six `falls.csv` columns, which hold no `falls_id`, plus the codes and `geom`.
   - The scripts use the identical spec (`vignette_falls_table()`), and the bundled `falls` carries exactly those columns.
   - The fix's other copies: `working.vignette_falls` is named nowhere else in the vignettes as a bare table. `fwa-network-query.Rmd` and `habitat-pipeline.Rmd` use `working.falls` only as a break source, which takes no column preset.
   - The `crossings` entry's preset columns all exist in `working.vignette_crossings`.
2. **The partial-load cleanup** (`data-raw/vignette_shared.R:64-117`):
   - `tryCatch()` evaluates the loop in the function's frame, so `created <- c(...)` updates the variable the handler reads.
   - A table is recorded right after its `CREATE`, so a failed `dbAppendTable()` drops it.
   - The placement check's `stop()` is caught too. The handler re-raises the original condition.
   - The callers' `finally` still holds `character(0)` on that path, so nothing is dropped twice, and dropping twice would be harmless anyway (`IF EXISTS`).
   - An interrupt outside a query is not caught by `error =`. The window is the R code between statements, and an interrupt during a query surfaces through RPostgres as a cancelled-statement error, which is caught. Not raised.
3. **The unordered reads:**
   - `fwa_bcboundary.bcboundary_id` is that table's primary key (fwapg `db/schema.sql`), so the `ORDER BY` is on a unique key.
   - `roads`, `fsr` and `railway` are sorted after the clip and before the highway / other split. The zero-row `railway` case sorts to zero rows.
   - `order(agg$id, method = "radix")` sorts in C collation. The vignette selects rows by `id`, never by position.
   - Other reads the scripts bundle all end on a unique key or pass through `vignette_rows_sort()`:
     - `before`, `classified` and `scenarios`: ordered on `(linear_feature_id, downstream_route_measure)`.
     - `hab`: ordered on `(linear_feature_id, id_segment)`. Derived `id_segment`s come from a `row_number()` with its own `ORDER BY` (`R/frs_break.R:703`).
     - `crossings`: ordered on `(downstream_route_measure, aggregated_crossings_id)`.
     - `breaks_access_sf`: rows that tie on `(blue_line_key, downstream_route_measure)` are identical in every selected column.
     - `wsg`: ordered.
     - The `waterbodies`, `all_wb`, `falls`, `result` and fish observation tables: sorted by `vignette_rows_sort()`.

## Noted, not raised

- `data-raw/bcfishpass_falls.R:12` and `data-raw/bcfishpass_crossings.R:15` call `fresh::frs_db_conn()`, which reaches the installed namespace ("A `data-raw/` script must load the source tree"). Connection resolution is unchanged across every release since #213 (0.36.0), and the installed copy here is 0.57.1, so the connection resolves the same way it would from the source tree. `data-raw/wsg_outlet.R` does the same.
- `vignette_rows_sort()` breaks ties on `st_as_text()`, which writes 7 significant digits, so geometries that agree to within about a metre would not be separated. No bundle holds such a tie (measured above).
