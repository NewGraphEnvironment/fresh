# Findings — Backlog sweep 2026-12-14 (#378)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.

## Sweep exploration (2026-12-14)

- Step 0: the repo is public; `planning/backlog.md` exists, so this pass appends. Step 1: no research file flagged; 30 open issues; `backlog_moves.sh unplaced` names #376 and #378 (this sweep) only.
- Read in full: #376 (no comments), #374 and its claim comment, #372 (no comments). #376's body names move 15 as the move it was split from.
- Move 15's state: PR #377 is open on branch `374-backlog-move-15-vignette-bundles-on-the`. It edits `inst/extdata/fwa_network_query.rds`, `vignettes/fwa-network-query.Rmd` and its archive only; `vignettes/subbasin-query.Rmd` and `inst/extdata/subbasin_data.rds` are left as on `main`. Its owed item: #372 stays open for #376's piece, to be marked done by hand once that lands.
- Its archived findings measured the subbasin area on the bundled rules: 10 lake-only segments (was 74), 0 of the area's 2,167 segments differ between the area-limited and the whole-group run (corrected 2026-12-15: 3,262 is the classified-row count, not what was compared).
- The second database: `to_regclass()` on `whse_basemapping.transport_line`, `whse_forest_tenure.ften_road_section_lines_svw`, `whse_basemapping.gba_railway_tracks_sp` and `whse_basemapping.fwa_stream_networks_sp` in each database reachable from the planning session: one held all four; the local fwapg built from `docker/` held only the FWA network (and bcfishobs); a third held the railway, FWA and bcfishobs but neither road layer. Connection details are kept out of this public repo.
- No code merged since the last pass: `origin/main` is 6677dbd, that pass's merge (v0.61.0), so no placed issue's premise was re-probed.
- Other repos: link's open issues and pull requests searched for `parameters_habitat_rules` and `rules.yaml`. One hit, a minimal-network bundle reading another discharge source: it changes no rule in the default rules file fresh syncs.
- The draft (`backlog_draft.md` under the git dir): `lanes` adds one pair, `CLASH 15 16` on the two files; `unplaced` over the frozen set names only #378. The draft and the umbrella body both scan clean with `public_leak_scan`; `members_check.sh --list` reads #376 and #372 under batch 18.

## Frozen set

#41
#65
#85
#167
#257
#265
#275
#288
#300
#304
#322
#325
#330
#334
#335
#336
#349
#351
#352
#353
#355
#357
#358
#362
#365
#370
#372
#374
#376
#378

## Errors Encountered

| Error | Resolution |
|-------|------------|
