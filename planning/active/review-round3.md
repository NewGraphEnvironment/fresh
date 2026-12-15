# Review round 3 (branch 379-backlog-move-16-the-subbasin-query-bundl)

## Checklist read

- code-check-infra.md: not read; the diff provisions and runs no infrastructure.
- code-check-r.md: read by heading, "Regenerated binaries churn git even when nothing changed" and "A database driver's value is not a base R type — and it fails twice" in full; the headings on `nzchar(NA)`, `match()` and NA, knitr chunk labels, and base-name shadowing by their index lines (not the section text); about 190 other headings not read.
- code-check-shell.md: not read; the diff has no shell code (git and grep probes were run read-only for this review).
- code-check-spatial.md: not read beyond the index; the diff changes no spatial code, and the sf checks below were probes of the bundle.
- code-check.md: Mechanisms "Written data outlives the fix" read as prose; "A proxy is not the property", "Verification that reads its own output" and "One fact derived twice" applied from the index lines and the earlier rounds' reading, not re-read; the standalone and security rules not read.
- index, diff and changed files read from file.

## Verification done

All probes were R scripts in the scratchpad (not the repo), run on `origin/main`'s bundle and this branch's.

- **Bundle, whole.** Same element names and order in `d` and in `d$result`. For every table, the same class, column names, column classes, attribute names (`sf_column`, `agr`), CRS and geometry column name. Row order is the same: habitat `linear_feature_id` is identical to the old one row by row. `aoi`, streams, lakes, wetlands, crossings, falls, `roads_other`, `highways`, `fsr`, `railway`, `bc` and `wsg` are `all.equal` to the old ones. Only `fish_obs` (102 -> 117 rows, same columns) and `habitat` (same 3,262 rows, same geometry) differ.
- **Habitat columns.** `accessible`, `spawning` and `stream_order` differ in 0 rows. `rearing` differs in 154 rows, `lake_rearing` in 46 and `habitat_type` in 164, and nothing else moved. Class counts, 0 -> 110 rows both rearing and lake rearing, 74 -> 10 lake-only, class lengths in km (37.4 -> 0.5, 50.6 -> 80.0, 119.1), 537 -> 539 rows and 496 -> 499 streams with a class, and the area totals in metres (964,725 / 478,442 / 119,143 / 199,187 / 41,547) all match `findings.md`. The total length is the same in both bundles.
- **Fish observations.** All 102 old ids are in the new set at the same blue line key and measure. 42 keep the same species and 37 the same date, as findings say. 27 are coho (8 before). No duplicate ids. The date range is unchanged. The 8 points outside the polygon (4 coho, 4 chum, all at one measure) sit on bundled stream segments, and the old bundle had 1 such point, so it is not new behaviour of this branch.
- **Embedded strings and metadata.** The serialization header (R version) is identical to the old file's. No machine path, host, user or timestamp in any character column or in the decompressed stream. Attributes beyond `sf_column` and `agr` are absent.
- **Vignette knit.** The tree at `HEAD` was installed into a scratch library (fresh 0.61.1, which imports bit64, so the `integer64` `linear_feature_id` takes the `anyNA`, `setequal`, `unique` and `anyDuplicated` methods in the `data` chunk) and the vignette rendered against it. It knits; the rendered inline line reads 2167 stream segments, 499 with coho habitat, 89 lakes, 323 wetlands, 341 crossings, 27 coho of 117 observations, 4 falls, 178 road, 19 forest service road and 10 railway segments, as the bundle holds. The new names `hab`, `both` and `n_hab` are not reused later; the plot chunk assigns `co` from `result$habitat` (a separate copy), and `d` was already there. `hab` is read before `co$habitat_type` is turned into a factor, and the pins use the character column.
- **Planning files.** Every measurement in `findings.md` that the bundle can show matches it (above); the database-side claims (0 of 2,167 differ against the whole Bulkley group, the second run printing `unchanged`) cannot be re-run here and rest on the recorded runs. No host, port, tunnel, database name, user, credential or private-repo link in `planning/active/*.md`; the databases are named "first database" and "layers database" only. The `progress.md` resume block names the maintainer's local checkout by a home-relative path (kind: local path, lines 19 and 23); it is not one of the facts the rules bar and I did not count it as a finding.
- **Phase 4 claims.** `git diff origin/main...HEAD --stat` shows only the bundle, the vignette and `planning/active/` files; nothing under `R/`, `tests/`, `man/`, `data-raw/` or `NEWS.md`. The rules file's last commit on the local `origin/main` ref is still the one recorded at Phase 1 (this read did not fetch). The only remaining "0.60.1" statements are `NEWS.md` lines 3 and 9, which the plan leaves to `/gh-pr-merge`.

## Clean
No issues found.
