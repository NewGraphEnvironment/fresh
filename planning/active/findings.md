# Findings — Backlog move 4: docs, naming and research re-verification (#321)

## Issue context

**If we do it:** the README says what fresh is for and lists what has shipped, and every research file carries a Verified date. **If we never do:** the README and the website built from it keep a stale capability list and roadmap.

This is move 4 of `planning/backlog.md` (#315). Run `/planning-init <this issue>`: its batches are the scope, one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 4, and leaves it out of `planning/backlog.md`: the next `/backlog-sweep` reads an issue the file does not name as unplaced, and folds it into a move other than this one.

## Batch 9: Docs, naming and research re-verification

**Why here:** A writing and housekeeping pass: the README and DESCRIPTION, the two verb-first `data-raw/` names, vignette citations, a `data-raw/` default, and two research files with no Verified date.

**Touches:** `README.md`, `DESCRIPTION`, `_pkgdown.yml`, `data-raw/audit_persist_282.R`, `data-raw/audit_habitat_293.R`, `data-raw/pipeline_wsg.R`, `vignettes/`, `research/fwa_waterbody_key_polygons.md`, `research/fwapg_channel_width.md`, `research/id_segment_identity.md`

**To decide at the gate:**

- The README's opening line.
- #299: rename both audit scripts (the issue named one; a second has since appeared).

| issue | title |
|---|---|
| #303 | README: open with what fresh is for, then the capability list |
| #255 | README: add channel width, discharge models and lake/wetland rearing; fix stale roadmap and links |
| #299 | data-raw/audit_persist_282.R is the only verb-first script name in data-raw/ |
| #11 | Add proper citations and references to vignettes |
| #227 | pipeline_wsg.R defaults to BULK when no watershed group is given |
| #316 | re-verify research/fwa_waterbody_key_polygons.md |
| #317 | re-verify research/fwapg_channel_width.md |




## Exploration, 2026-12-02

- Local fwapg (`localhost:5432/fwapg`, container fresh-db) holds `fwa_stream_networks_channel_width` (4,907,429 rows, which equals the research file's source total) and `fwa_stream_networks_mean_annual_precip`. It has no `fwapg.channel_width_modelled`.
- `fwa_lakes_poly` has 386,025 polygons today. The research file's 386,014 counts keys, so the build has to re-count keys before comparing.
- link's site now lives at `www.newgraphenvironment.com/link/` and lists one article, `pars-habitat-connectivity`. `reproducing-bcfishpass.html`, `habitat-bcfishpass.html` and `reference/lnk_source.html` are 404.
- fresh is a public repo. `data-raw/` scripts name a tunnel port in five places.
- `NEWS.md` tops out at released 0.57.1; it has no development heading.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| The zotero MCP did not connect this session | The bib sources entries from `citation()`, project metadata or `/zotero-api` at build time |
