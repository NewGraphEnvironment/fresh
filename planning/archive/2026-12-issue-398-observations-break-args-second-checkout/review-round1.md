## Checklist read

- `code-check-infra.md`: in full
- `code-check.md`: the prose of all 14 headings under `## Mechanisms` (table rows skipped), "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it", "Process Visibility", "Secrets in Committed Files", "Firewall Defaults", "Credentials", "Gitleaks pre-commit hook"; 18 headings not read
- `code-check-r.md`: "`on.exit()` at a script's top level never fires", "A `data-raw/` script must load the source tree, not the installed package", "Regenerated binaries churn git even when nothing changed", "Tests that silently do not run", "A `skip_if_not()` skips only its own `test_that()` block", "`identical()` on two reader results tests the reader, not the file", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "`expect_false(identical(x, y))` cannot fail when the two are different types", "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "Rscript reads a script as it runs, so never edit a script while a run of it is in flight", "A `function(...)` mock hides arguments the real callee no longer accepts"; 127 headings not read
- `code-check-shell.md`: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "Quoting", "Heredoc precedence in pipelines", "A heredoc whose body contains its own delimiter ends early, and the rest runs as shell", "Paths", "`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`", "`a && b || c` runs `c` when any step before the `||` fails"; 70 headings not read
- `code-check-spatial.md`: "Canonicalize geometry before hashing it — ring order and orientation are not fixed by topology", "An ogr2ogr load's column order depends on whether it was the database's first"; 101 headings not read

index, diff and changed files read from file

## Clean

No issues found.
