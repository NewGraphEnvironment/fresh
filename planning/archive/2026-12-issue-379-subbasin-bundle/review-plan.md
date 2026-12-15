# Plan review for #379 (backlog move 16, the subbasin-query bundle)

Blockers raised: 0
Owner forks: 0

Reviewed 2026-12-15 by an unnamed read-only Plan agent against the issue, backlog batch 18, the script, the vignette and the archived sibling build (batch 17). Each finding was probed or read before it was folded.

## Findings and verdicts

| # | Category | Finding | Verdict |
|---|----------|---------|---------|
| 1 | Ordering | The second run (`unchanged`) came before the commit; the script compares with the file on disk | folded: Phase 2 commits the bundle, then runs again |
| 2 | Ordering | The whole-group re-measure should finish before README numbers are fixed | folded: it sits before the commit in Phase 2 |
| 3 | Gap | The first database must hold more than the plan said; a bcfishobs view with no rows sends the observations to the layers database | confirmed by probe (the local view holds 0 rows); my plan's assumption was wrong; folded in "Decided at the gate" and Phase 1 |
| 4 | Gap | The script prints no source database per layer group | folded: a scratch probe in Phase 1, recorded as "first database" / "layers database" |
| 5 | Gap | The whole-group re-measure lacked its recipe (falls load, `aoi = "BULK"`, distinct label, cleanup) | folded into Phase 2 |
| 6 | Gap | Rows and `linear_feature_id`s were both called segments (3,262 rows over 2,167 streams, checked) | folded: a units note in Phase 2, an inline-line step in Phase 3 |
| 7 | Gap | The vignette never states the 10 km rule its new sentence relies on | folded: Phase 3 adds the rule sentence, as `fwa-network-query` has it |
| 8 | Gap | Nothing re-checks the rules file at PR time (weekly rules-sync) | folded: Phase 1 records it, Phase 4 re-reads it |
| 9 | Gap | `--no-environ` drops `LAYERS_PG*` from `.Renviron` | folded into Phase 1 |
| 10 | Gap | Baseline can come from `git show HEAD:`; compare fish observations by `fish_observation_point_id` | folded |
| 11 | Assumption | The old bundle's observations may have come from either database | covered by the Phase 2 comparison |
| 12 | Assumption | The 10 lake-only and 0 of 2,167 expectations carry from the sibling build | kept as expectations, with a non-zero count stated as a measurement |
| 13 | Assumption | The knit needs tmap, gq, bookdown, sf | folded into Phase 3 |
| 14 | Scope | The caption and legend do not say "Lake rearing" is now only lake segments failing the rearing rule | folded into Phase 3's caption step |
| 15 | Scope | PR needs `Bump: patch`; do not copy the private-repo link PR #377 carried; NEWS lines 3 and 9 are for `/gh-pr-merge` | folded into Phase 4 |
| 16 | Hygiene | Evidence and findings must name no host, port, database name or user | folded into Phase 4 |
| 17 | Acceptance | A `stopifnot()` for "counted and drawn once", and a grep for "0.60" and "bundled up to" in `vignettes/` | folded into Phase 3 |

Nothing in the plan put a host, port, tunnel or private repo into this public repo.

## Files the plan names

inst/extdata/subbasin_data.rds
vignettes/subbasin-query.Rmd
data-raw/vignette_subbasin_query.R
data-raw/vignette_shared.R
data-raw/bucket_connected_check.R
inst/extdata/parameters_habitat_rules.yaml
inst/extdata/falls.csv
inst/extdata/crossings.csv
NEWS.md
planning/backlog.md
