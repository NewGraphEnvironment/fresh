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

## Phase 3: vignette citations, 2026-12-02

- **Bib sources.** The zotero MCP did not connect, so the entries come from a read-only copy of the local Zotero database, under Zotero's own citation keys: fwapg, bcfishpass, bcfishobs, FWA stream network / lakes / wetlands, Known BC Fish Observations, the Digital Road Atlas and Forest Tenure Road Section Lines. The railway layer (`gba_railway_tracks_sp`) is not in Zotero; its entry is written from the BC Data Catalogue page (Railway Track Line, GeoBC). The R package entries are each package's `citation()` first entry; fresh's and gq's drop the version, which changes every release.
- **Packages cited are those the chunks call:** fresh, sf, gq, tmap, knitr. DBI and bookdown are not cited: no chunk calls DBI, and bookdown is only the output format.
- **No place-name source.** The Office of the Wet'suwet'en site (Zotero `OfficeWetsuweten2021`) is live but does not name Neexdzii Kwa or Wedzin Kwa, so it attests no place name; none is cited, as the plan required.
- **Pre-knit pair check.** The plan's command strips `` ```r `` blocks from the knitted file, but knitr writes them as `` ``` r ``, so the diff is noisy. It still works as an invariant: compared on its `<` / `>` content lines (line numbers move when both files gain the same lines), the output on `origin/main` and on the branch is identical for both pairs.
- **Rendered check.** Built into a scratch destination after installing the branch: 0 `@ref(` in every article, and each article's reference list has one entry per distinct `[@key]` in its source (8, 6, 14), none unresolved.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| The zotero MCP did not connect this session | Read a copy of the local Zotero database for entries and citation keys |
