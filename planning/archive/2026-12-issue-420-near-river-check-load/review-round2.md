## Checklist read

- `code-check-infra.md`: in full.
- `code-check-python.md`: in full.
- `code-check-r.md`: read "A database driver's value is not a base R type", "An `information_schema` lookup by the literal table name", "Postgres row order is never fixed", "`on.exit()` at a script's top level", "A `data-raw/` script must load the source tree", "`sprintf(\"%g\", x)` writes `Inf` and `NA`", "`c(name = x)` keeps `x`'s own name", "`nzchar(NA)` is TRUE", "`paste()` with a zero-length argument", "A value compared as `::text`"; 132 headings not read.
- `code-check-shell.md`: read "`git diff a..b` compares TIPS", "Git plumbing calls whose default answers a different question", "A failed `git fetch` leaves the comparison"; of "`gh` CLI" only the opening; the other headings (75 counting that one) not read in full.
- `code-check-spatial.md`: none read (103 headings; the change has no terra, sf, GDAL or FWA query logic of its own).
- `code-check.md`: the prose of all 14 `## Mechanisms` headings, plus "Documentation Staleness" and "Test the cold/create path"; 23 not read.
- index, diff and changed files read from file

## Clean

No issues found.

What was checked:

- **Guard before writes:** in both scripts, the only database work ahead of `nr_load_guard()` and `nr_load_stamp()` is the connection, and both only read. The output folder and `DROP SCHEMA` come after.
- **Stamp against values read:** the `wet_load` filter (dataset and `historical` scenario) and the comment fallback match what wet 0.15.0's loader writes, read from the installed package. Its load record and table comment are written in the same transaction as the rows.
- **Dropping `near` between the walks:** `frs_near_river()` creates the table again for the 20 km walk. The later readers (mismatch check, bank offsets, counts, Coffin Creek line, rows at or above q, and the starts pool in the reference SQL branch) want the 20 km rows only, or `near_1km`, which is copied before the drop. The reference SQL branch was read, not run.
- **Helper run:** on the local database with session temp tables: the load-record path, the comment fallback with its note, the guard's refusal on the local table, and an absent table all behaved as described. The two check scripts were not run.
- **Private text:** searched the diff and commit messages for home paths, host names and private repository names; nothing found.
