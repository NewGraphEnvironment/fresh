# Review round 6

## Checklist read
Read code-check.md "A guard's scope, escape hatches, and remedies" and "A proxy is not the property" in full; index, diff and changed files read from file.

Scope: the round-5 delta (`git show HEAD -- vignettes`), then the whole branch's vignette diff (`git diff $(git merge-base origin/main HEAD)...HEAD -- vignettes`). Bundle read with R from `inst/extdata/subbasin_data.rds` (old bundle from `origin/main` for comparison). Scratch output in the session scratchpad, not the repo.

## Enumeration

Population facts measured on the bundle: 2,167 stream segments (`result$streams`, no duplicate `linear_feature_id`, none NA in `result$habitat`, `setequal` with the habitat ids TRUE); 3,262 pieces (rows of `result$habitat`, no duplicate geometries, none zero length, piece lengths per stream sum to the stream length within 3e-12 m); 539 classed pieces (270 Spawning, 259 Rearing, 10 Lake rearing); 2,723 unclassed.

| quantifier / claim | population | measured | verdict |
|---|---|---|---|
| "splits the stream segments ... which gives 3262 pieces" (`nrow(hab)`) | 3,262 rows, 2,167 segments | 3,262 rows; the breaks in the build are falls plus gradient classes (`vignette_habitat_run`, `vignette_falls_source`); every segment has at least one piece (setequal) | true; the sentence no longer says "each" or "at most one" |
| "A piece that is both rearing and lake rearing is classed, and drawn, as rearing" | the 110 pieces with `rearing` and `lake_rearing` | 110 of 110 have `habitat_type == "Rearing"`; 0 of them are spawning (spawning and lake_rearing: 0 pieces), so the Spawning > Rearing > Lake rearing priority in the script never overrides it; the map draws every non-NA class | true, and pinned by `all(habitat_type[both] == "Rearing")` |
| "the lake rearing class holds only the 10 pieces ... that do not also meet the rearing rule" | 120 `lake_rearing` pieces: 110 both, 10 lake only | class "Lake rearing" holds exactly 10, all lake-only; none of the 10 is spawning | true; pinned by the new `identical()` |
| "0.5 km of the 199.7 km of classed habitat" | 539 classed pieces | lake-only 0.5 km, classed 199.7 km (all pieces 964.7 km) | true |
| "barely visible on the map" | 10 pieces, 0.5 km | 0.05 percent of the shown stream length | true (judgement, supported) |
| fig.cap "green, only where a lake piece does not also meet the rearing rule" | 120 lake pieces | 10 drawn green, 110 drawn as rearing | true |
| "`r n_hab` of them with coho habitat" (499 of 2,167) | 2,167 segments | 499 distinct `linear_feature_id` with a non-NA class (matches findings, 496 -> 499) | true |
| "Lake rearing counts only where coho spawning lies within 10 km of the lake along the network" | the coho lake rule in the bundled rules | the L rule has `requires_connected: spawning` and `connected_distance_max: 10000.0`; no other rule sets `lake_rearing` | true |
| "Here those are the stream segments between the two points" | `result$streams` | the habitat run's AOI is `linear_feature_id IN (result$streams ids)` | true |
| "None does ... the same habitat on every stream shown" | 2,167 segments | findings.md records 0 of 2,167 differ on row count, length and the four flags (max difference 0 m) against the whole group run; prose says "habitat", the check was per flag in metres and row count, which is what "the same habitat" asserts here | supported |
| "(`barrier_ind = TRUE`, the only falls the bundled table holds)" (unchanged line, checked anyway) | 3,294 rows of `falls.csv` | all TRUE | true |
| `identical(lake_only, hab$habitat_type %in% "Lake rearing")` | two length-3,262 logical vectors | both plain logical, no names, no NA (`%in%` and `& !both` over `%in% TRUE` cannot give NA); TRUE for the right reason (10 TRUE each). Would fail, correctly, if a lake-only piece were also spawning (it would carry class Spawning) or if a non-lake-only piece were classed Lake rearing; cannot pass on a false claim because it equates the two sets whole | sound |
| `setequal` / `anyDuplicated` on `integer64` ids with bit64 not attached | 2,167 and 3,262 ids | works on the raw doubles (values are denormals, not NaN patterns); the vignette knits | works, not a defect |
| render | vignette | `R CMD INSTALL --library=<scratch>`, then `rmarkdown::render` of a copy with the scratch library first: knits, all pins pass; the paragraph reads "gives 3262 pieces here ... holds only the 10 pieces (0.5 km of the 199.7 km of classed habitat) ..." | ok |
| private facts in committed text | branch diff minus the rds | no host, port, address or credential in the vignette or planning files (grep over the diff) | none |

No quantifier in text the branch wrote is false for part of its population. The round-5 paragraph states only the piece count, the both-classed-as-rearing rule (110 of 110), and the lake-only count and length; each is read from the bundle at knit time and the two class claims are pinned by `stopifnot()`.

## Clean
No issues found.
