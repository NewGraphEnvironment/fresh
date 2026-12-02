# Task: Backlog move 4: docs, naming and research re-verification (#321)

**If we do it:** the README says what fresh is for and lists what has shipped, and every research file carries a Verified date. **If we never do:** the README and the website built from it keep a stale capability list and roadmap.

This is move 4 of `planning/backlog.md` (#315): batch 9, members #303, #255, #299, #11, #227, #316, #317. One PR.

## Decided at the gate

No plan gate in this pane: parked for the coordinator's plan gate. Decisions below were taken while drafting, as mechanism (each with its reason); the owner's two forks were answered at the resume, 2026-12-02 (the last two entries).

- **No R/ code changes.** (Round 1 of the branch review changed one roxygen sentence in `R/frs_channel_width.R`, documentation only, which this branch's own re-measurement refuted.) The diff touches docs, vignettes, `data-raw/`, `research/`, `_pkgdown.yml`, `DESCRIPTION`, `NEWS.md`, so no link suite run is needed. The check that can fail is that no README or vignette names an unexported function (`frs_trace_downstream` is the known case); an empty `R/` diff is true by construction and proves nothing (review finding 14).
- **NEWS gets a development heading.** `NEWS.md:1` is `# fresh 0.57.1`, tagged and released, so there is no development heading to write under: add `# fresh (development version)` at the top and change no version (review finding 7).
- **GitHub About text changes after the merge, not in Phase 1**: `gh repo edit --description` is live public state, and the PR has not been reviewed then (review finding 10). It is under "Owed at the end".
- **Every link in README.md and the vignettes is checked by HTTP status**, not only the two known dead ones: `lnk_source.html` (README.md:91) is a third 404 (review finding 1). The README and vignettes keep linking fresh's site at `newgraphenvironment.github.io/fresh/` (it still serves 200, and the vignettes' many function links point there); link's pages point at `www.newgraphenvironment.com/link/`, where link's site now lives.
- **The README's Pipelines block (outside the generated markers) stays.**
- **The tunnel port is scrubbed from `pipeline_wsg.R` only, the file this move edits.** The same port and user text sit in four other `data-raw/` scripts (`bcfishpass_crossings.R`, `bcfishpass_falls.R`, `example_byman_ailport.R`, `vignette_habitat_pipeline.R`), outside this batch's Touches; Phase 2 files one issue for them rather than widening the move (review finding 11).
- **The README Roadmap section is removed, not trimmed.** `readme.md` ("Leave out what another file already keeps") keeps roadmaps out of a README; #114, #28 and #29 are closed and #41 / #44 stay as open issues. #255's task "move finished roadmap items out of the roadmap" is met by removing the section.
- **The Ecosystem block stays untouched.** It is generated from soul's `ecosystem.yml`; fresh's row there is another repo's text.
- **README figure declined this pass.** `readme.md` asks for one, no member issue does, and it needs a committed script on real data; leave it for a later issue (not filed here unless the owner wants it).
- **Dead links fixed as part of #255 / #11:** README.md:94 links link's `reproducing-bcfishpass.html` (404 on the moved site; link's site now holds one article, `pars-habitat-connectivity`); `vignettes/habitat-pipeline.Rmd:25` links link's `habitat-bcfishpass.html` (404). Both repoint to what exists on link's site today, checked by HTTP status at build time.
- **Every `\@ref()` in `vignettes/habitat-pipeline.Rmd` is rewritten as prose** ("the figure below", "the table above") under #11, since `r-packages.md` says they compile to a literal on pkgdown. There are 6, on lines 201 (two), 268, 286 and 315 (review finding 2).
- **#11 citations go through one `vignettes/references.bib`**, with `bibliography:` in each vignette's YAML and `[@key]` in the prose (`writing.md`, "Name, link and cite the software"). Following that rule, every package a vignette uses is cited at its first mention from its own `citation()`: fresh, sf, DBI, tmap, gq, bookdown and any other the chunks call. So are the data, each to its publisher: the BC Freshwater Atlas (GeoBC), and FISS and PSCIS wherever a vignette uses them. fwapg and bcfishpass (Norris) are cited too (review finding 4). Software and data entries come from each project's own citation or repository metadata. Zotero is used where it holds the entry; if `/zotero-api` cannot be reached, the entry is written from the publisher's page and that is said in `findings.md`. A Wet'suwet'en / Neexdzii Kwa place-name source is cited only if a real one is found; none is invented.
- **The pre-knit vignettes (`fwa-network-query`, `subbasin-query`) are edited by hand in both `.Rmd.orig` and `.Rmd`, prose and YAML only, with no re-knit.** knitr copies prose and YAML through verbatim, so a hand edit gives what a re-knit would, and a re-knit needs the DB and churns figures. A figure caption lives in the chunk header in `.orig` and as `![...]` in `.Rmd` (`fwa-network-query.Rmd.orig:71` against `.Rmd:100`), so a caption edit is made in both forms. The check runs for each pair on `origin/main` and on the branch, and the two outputs must match: `diff <(sed '/^```{r/,/^```$/d' X.Rmd.orig) <(sed '/^```r$/,/^```$/d; /^!\[/d' X.Rmd)` (review finding 13).
- **`data-raw/pipeline_wsg.R` (#227):** the argument check moves above `devtools::load_all()`; with no argument it prints the usage block and `quit(status = 1)`. The header's `# default: BULK` line becomes an example. While editing the header, the line naming a specific tunnel port is restated generically ("point the `PG*` vars at a database with the `bcfishpass` schema"): this is a public repo (`feature-workflow.md`).
- **#316 / #317 re-measurement through committed `data-raw/` scripts**, not ad-hoc queries (CLAUDE.md, "Data generation"): `data-raw/waterbody_key_polygons_check.R` and `data-raw/channel_width_check.R`, each writing a summary CSV under `data-raw/logs/<topic>_<issue>/`, so each research file's `**Produced by:**` names a script. They connect through `frs_db_conn()` with all five `PG*` vars set for the run, pointing at the local fwapg. The `fwapg/extras` channel-width source citation stays as a reference to fwapg's repo.
- **#316: the NATR BT figure (139 of 899) is not re-derived.** It needs a habitat run and belongs to #237's measurement, so it stays, dated to that issue. The polygon-key table is re-measured: the script adds lakes, the 0.5 ha threshold, the total key counts and the NULL keys to the archived wetland query (`planning/archive/2026-10-issue-237-wetland-floor-rear/README.md:28`). The "How fresh tests area" claim is re-read against `R/utils.R` and `R/frs_habitat_predicates.R` (both still use `area_ha >=`), and the file names those lines (review finding 9).
- **#317 re-measures what fwapg alone answers:**
  - the source counts and the Bulkley order-1 counts;
  - the formula parity table, with the row count reconciled: the file says 11,334, the archive's round 3 says 11,337 (`findings.md:112`);
  - the "exact on fwapg's own inputs" claim, wherever `fwapg.channel_width_modelled` exists. It does not on the local fwapg, so where it is missing the claim stays dated 2026-10-07 and says why;
  - the `stream_order > 1` source claim, read against the fwapg checkout at the commit the local database was built from;
  - in the "Segments with no inputs" section, the counts #324 did not re-measure (366,377 of 4,907,441, and 219 side channels / 75 km). Until they are re-run they carry their own date, so the section's 2026-11-26 date does not cover them;
  - the VCA crossovers, which are arithmetic and are recomputed in the script.

  #324 rebuilt the local database, so stored MODELLED may now match the current inputs. The parity table and the "drift between snapshots" sentence may need rewriting rather than new numbers, and the file is revised to say whatever the measurement shows (review finding 8).
- **Version bump: patch.** Docs and scripts only; `Bump: patch` in the PR body, NEWS bullet under the development heading.
- **README opening (Open decision 1, answered 2026-12-02): the draft, shortened, naming conservation and restoration.** The line: "fresh places fish, habitat and crossing data on BC's stream network and walks it upstream and downstream, so habitat models can be built and rerun anywhere on the Freshwater Atlas. It shows which streams fish can reach and how much spawning and rearing habitat each holds: the intrinsic habitat potential that conservation and restoration plans rank barriers and reaches by." DESCRIPTION's `Description:` and the GitHub About text say the same.
- **#299 (Open decision 2, answered 2026-12-02): rename both** (option a): `audit_persist_282.R` becomes `persist_audit_282.R` and `audit_habitat_293.R` becomes `habitat_audit_293.R`, with every citation option (a) lists updated; `data-raw/logs/habitat_293/` keeps its name.
  - Update the live citations: `research/id_segment_identity.md:11` (it cites only the habitat script), each script's own usage lines, and the persist script's default output path (`audit_persist_282.R:47`).
  - Update the path in the #282 archive `README.md` and `findings.md`, and in the #293 archive's `findings.md` / `task_plan.md`, as #299 asks.
  - Edit #282's body and PR #298's body. NEWS gets a bullet naming old and new paths, so the released 0.53.0 and 0.54.0 entries still lead somewhere.
  - Review rounds and `planning/backlog.md` stay as history.

## Phase 1: README, DESCRIPTION and reference index (#303, #255)

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" <origin> 321 <branch> --batch 9` (T from `soul_published_tree`); on a non-zero exit or any line but `FREE`, build nothing of this batch, write the line under `## Open decisions` and stop
- [x] Read the owner's answers in #321's body (`### Answered at the plan gate`) and record them in "Decided at the gate"
- [x] README: open with the approved line (Open decision 1), then the capability list as the full account
- [x] README: add shipped capabilities, each verified against NAMESPACE / NEWS before writing: `frs_channel_width()`, per-group channel-width and discharge (`cw`, `mad`) habitat models, lake and wetland rearing that requires spawning nearby, batch `frs_point_snap()`; say "intrinsic habitat potential"; "fish habitat definitions" in prose per #303
- [x] README: remove `frs_trace_downstream()` (internal) from the primitives list. The outputs list gains `wetland_rearing`. The wrapper list (README.md:83) gains the exported `frs_habitat_access`, `frs_habitat_overlay`, `frs_habitat_partition`, `frs_habitat_predicates` and `frs_habitat_species`, each checked against NAMESPACE. Drop "six-phase"
- [x] README links: check every URL by HTTP status (`curl -sL -o /dev/null -w '%{http_code}'`). Repoint or drop `lnk_source.html` (404), and repoint `reproducing-bcfishpass.html` (404) to link's site as it is today
- [x] README: remove the Roadmap section
- [x] DESCRIPTION `Description:` rewritten to match the opening (the GitHub About text waits for the merge)
- [x] `_pkgdown.yml`: `reference:` sections grouped by purpose, all 50 exports listed; `pkgdown::check_pkgdown()` clean
- [x] Commit with the ticks; review by `/code-check branch` in Phase 5 (branch mode, `feature-workflow.md`)

## Phase 2: data-raw names and the BULK default (#299, #227)

- [x] Rename per Open decision 2 and update the citations it names, issue and PR bodies included. Then `git grep` the old names: only the paths decision 2 leaves as history may remain
- [x] `data-raw/pipeline_wsg.R`: the argument is required and checked before `devtools::load_all()`. With none, print usage to stderr and exit 1. The header gets an example line, and the DB wording becomes generic
- [x] Verify: `Rscript data-raw/pipeline_wsg.R; echo $?` prints usage and `1` without loading the package or connecting
- [x] File one issue for the tunnel port and user text in the other four `data-raw/` scripts, written in general terms with no port number (this is a public repo): #340
- [x] Commit with the ticks; review by `/code-check branch` in Phase 5

## Phase 3: vignette citations and references (#11)

- [x] `vignettes/references.bib` holds every package each vignette calls (from its `citation()`), the data publishers (GeoBC for the FWA; FISS and PSCIS where used), and fwapg and bcfishpass. Its source is as decided above. Confirm `references.bib` is not matched by `.Rbuildignore`
- [x] `bibliography:` in the YAML of all three vignettes (both `.Rmd.orig` and `.Rmd` for the pre-knit two); `[@key]` at each first mention
- [x] `habitat-pipeline.Rmd`: the dead link to link's `habitat-bcfishpass` article is repointed, and all 6 `\@ref()` are rewritten as prose. Every vignette URL is checked by HTTP status
- [x] Pre-knit pairs: the exact diff command above gives the same output on `origin/main` and the branch
- [x] Install the branch, then build the articles (`pkgdown::build_articles()`). Check that `grep -c '@ref(' docs/articles/*.html` is 0, and that each article's references div holds one entry per distinct `[@key]` in its source
- [x] Commit with the ticks; review by `/code-check branch` in Phase 5

## Phase 4: research re-verification (#316, #317)

- [x] `data-raw/waterbody_key_polygons_check.R`: the polygon-key table for wetlands and lakes (keys, multi-polygon keys, max per key, straddling 1 ha and 0.5 ha, NULL keys) -> `data-raw/logs/waterbody_key_polygons_316/summary.csv`
- [x] `research/fwa_waterbody_key_polygons.md`: numbers revised in place where they moved; `**Verified:** <date> · **Issues:** #237, #316 · **Produced by:** data-raw/waterbody_key_polygons_check.R` header replacing the `Source:` line; the NATR BT figure kept, dated to #237
- [x] `data-raw/channel_width_check.R`: source counts, Bulkley order-1 counts, the formula parity by area input, the VCA crossovers -> `data-raw/logs/channel_width_317/summary.csv`
- [x] `research/fwapg_channel_width.md`: numbers revised in place; Verified line updated per section (the no-inputs section keeps its 2026-11-26 date); `**Produced by:**` names the script
- [x] `research/README.md` rows revised if a topic line changed
- [x] Commit with the ticks; review by `/code-check branch` in Phase 5

## Phase 5: release notes and PR

- [x] Add `# fresh (development version)` atop NEWS.md (no version change), with one bullet covering: the README, DESCRIPTION and reference index; the vignette citations; `pipeline_wsg.R` now requiring a group; and the renames under decision 2, old and new paths
- [x] `git grep -n -w -e frs_trace_downstream -- README.md vignettes/` is empty, and every `frs_*()` that README.md and the vignettes name is in NAMESPACE (link unaffected; no `R/` change). The check found `frs_waterbody_clip()`, named in subbasin-query as a future helper for #12; #12 closed with `frs_clip()` / `frs_network(clip =)`, so the sentence now names those
- [x] `lintr` on the touched `data-raw/` scripts (only hanging-indent hits remain, as in every existing `data-raw/` check script; `pipeline_wsg.R` 15 on main and on the branch); `devtools::document()` changes only `man/fresh-package.Rd`, which follows DESCRIPTION's `Description:`; `pkgdown::check_pkgdown()` clean
- [x] `/code-check branch` (three-round floor): five rounds, ended by enumeration; a defect inside a previous fix in rounds 3, 4 and 5 (`review-round1.md`..`review-round5.md`, `review-verdict.md`)
- [ ] `/planning-archive`, then `/gh-pr-push` with `Bump: patch`, `Closes` each of #303, #255, #299 (or as decision 2 says), #11, #227, #316, #317, #321

## Owed at the end (reported, done after merge)

- [ ] GitHub About text (`gh repo edit --description`) set to match the merged README opening and DESCRIPTION

## Validation

- [x] Tests pass (`devtools::test()`; no R/ code change, so a regression here is the environment): local fwapg, FAIL 0 / WARN 21 / SKIP 6 / PASS 2950, 2026-12-02
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Verification by change: README claims each checked against NAMESPACE and the code path (`readme.md`, "Check each claim"); links by HTTP status; `check_pkgdown()` for the index; the rendered articles for citations; `pipeline_wsg.R`'s exit status; research numbers from the committed scripts' CSVs.
