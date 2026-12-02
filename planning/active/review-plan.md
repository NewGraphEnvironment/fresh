# Plan review for #321 (backlog move 4), 2026-12-02

Blockers raised: 1
Owner forks: 1

The Plan agent reviewed the drafted plan against #321, its seven member issues and the files it names. I probed each finding before folding it in. Verdicts:

1. Gap: `lnk_source.html` at README.md:91 is a third dead link. **Confirmed** (404 on both link sites; `lnk_barrier_overrides.html` returns 200). Folded: every README and vignette link is checked by status.
2. Gap: there are 6 `\@ref()` in habitat-pipeline.Rmd, not 2. **Confirmed** (lines 201 ×2, 268, 286, 315). Folded.
3. Acceptance: grepping for `\@ref` in the HTML cannot fail. **Accepted.** Folded: grep for `@ref(`, and count reference entries against the `[@key]`s.
4. Gap: the #11 bib is narrower than `writing.md`'s citation rule (packages, data publishers), and nothing says what happens when Zotero is down. **Accepted.** Folded.
5. Gap: the plan misstated #299's own condition about the four other citations. **Confirmed** from #299's body. Folded into Open decision 2, as an owner fork.
6. Assumption: `logs/habitat_293/` must keep its name. **Confirmed** (the logs are committed). Folded.
7. Blocker: NEWS has no development heading. **Confirmed** (`# fresh 0.57.1` is at the top and tag v0.57.1 exists). Folded: add `# fresh (development version)`.
8. Gap: #317 leaves claims uncovered (11,334 against 11,337; the unmeasured counts in the 2026-11-26 section; the `stream_order > 1` source claim; possible drift after #324's rebuild). **Confirmed** for 11,337 (`findings.md:112`). Folded.
9. Assumption: the #316 query covers less than the table does; re-read the area test in R/. **Accepted.** Folded.
10. Ordering: the GitHub About change was in Phase 1. **Accepted.** Moved under Owed at the end.
11. Scope: the tunnel port is also in four other data-raw scripts. **Confirmed** (git grep). Decided: scrub only the file this move edits, and file an issue for the rest.
12. Gap: the README wrapper list misses five `frs_habitat_*` exports; there are 50 exports; the site domain; the Pipelines block. **Accepted.** Folded. The domain choice and keeping Pipelines are decided in the plan.
13. Assumption: hand-editing the pre-knit pairs is sound, but captions live in two forms, and the diff check needs an exact command. **Accepted.** Folded.
14. Acceptance: an empty `R/` diff is vacuous. **Accepted.** Replaced with a check that no unexported function is named.

## Files the plan names

README.md
DESCRIPTION
_pkgdown.yml
NAMESPACE
NEWS.md
.Rbuildignore
data-raw/pipeline_wsg.R
data-raw/audit_persist_282.R
data-raw/audit_habitat_293.R
data-raw/persist_audit_282.R
data-raw/habitat_audit_293.R
data-raw/waterbody_key_polygons_check.R
data-raw/channel_width_check.R
data-raw/logs/waterbody_key_polygons_316/summary.csv
data-raw/logs/channel_width_317/summary.csv
vignettes/references.bib
vignettes/habitat-pipeline.Rmd
vignettes/fwa-network-query.Rmd
vignettes/fwa-network-query.Rmd.orig
vignettes/subbasin-query.Rmd
vignettes/subbasin-query.Rmd.orig
research/fwa_waterbody_key_polygons.md
research/fwapg_channel_width.md
research/id_segment_identity.md
research/README.md
R/utils.R
R/frs_habitat_predicates.R
planning/archive/2026-10-issue-237-wetland-floor-rear/README.md
planning/archive/2026-10-issue-234-channel-width-every-segment/findings.md
planning/archive/2026-11-issue-282-persist-delete-key/README.md
planning/archive/2026-11-issue-282-persist-delete-key/findings.md
planning/archive/2026-11-issue-293-habitat-partition-delete/findings.md
planning/archive/2026-11-issue-293-habitat-partition-delete/task_plan.md
