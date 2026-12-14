## Checklist read

- code-check-infra.md: not read in full (no infrastructure in this diff); skimmed the index only.
- code-check-r.md: headings read for the bundle and vignette shapes (bundle churn, vignette bundles, inline R, `table()` on a factor); the other headings not read.
- code-check-shell.md: not read beyond the index (no shell in the diff).
- code-check-spatial.md: not read beyond the index (no spatial code changed).
- code-check.md: Mechanisms prose, the "One fact derived twice", "A guard's scope" and "Verification that reads its own output" shapes applied to the prose-versus-bundle check; the other headings not read.

## Clean
No issues found.

Checked against the code and the bundle (read-only):
- Bundle: 1184 Spawning, 1296 Rearing, 59 Lake rearing habitat segments, 363 lakes, 1293 wetlands, 21 falls, 8876 streams, 14896 classified pieces, 2022 km accessible, stream orders 1-6. The `n_type[[...]]` inline chunks evaluate (all three levels are present in the factor).
- Prose claims: coho's W and L rules both carry `requires_connected: spawning` with `connected_distance_max: 10000.0` (inst/extdata/parameters_habitat_rules.yaml); `.frs_bucket_connected()` reads spawning only from the job's own working streams table, and `vignette_habitat_run()` limits the job to an `aoi` of `linear_feature_id IN (...)`, so "reads that spawning only among the segments it classifies" holds. The "both rearing and lake rearing is counted once, as rearing" sentence matches the script's ranking (Spawning, then Rearing, then Lake rearing) and the plot's draw order (Lake rearing under Rearing under Spawning).
- The "whole Bulkley River watershed group gives the same habitat" claim rests on the measurement in findings.md (0 differing rows); it cannot be re-run here (no database) and was not contradicted by anything read.
- No remaining "0.60" or "bundled up to" in vignettes/fwa-network-query.Rmd; the one in vignettes/subbasin-query.Rmd is intentional (left as on main, follow-up fresh#376) and is still true while its bundle is old.
- `git diff origin/main...HEAD --stat` shows nothing under R/, tests/ or man/; origin/main has not moved since the branch point.
- Plan files carry no host, port or credential; the home-relative checkout path in progress.md's resume block has precedent in committed archive progress files.

index, diff and changed files read from file
