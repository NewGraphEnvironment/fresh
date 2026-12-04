# Code-check review, round 3 (branch 356-backlog-move-11-vignettes-on-fresh-s-own, HEAD e17a3413)

## Checklist read

- code-check-infra.md: in full (lines over about 220 characters read truncated).
- code-check.md: the prose of all 14 H3s under `## Mechanisms`, table rows skipped (the last six skimmed at their opening paragraphs). 25 other headings not read.
- code-check-r.md: 5 headings read: "`stats::aggregate()` has three separate silent behaviours, and each fails in a different direction"; "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent"; "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it"; "`identical()` on two reader results tests the reader, not the file"; "A `data-raw/` script must load the source tree, not the installed package". 131 not read.
- code-check-spatial.md: 0 headings read this round (round 1 read the FWA measure and lookup rules; no new spatial code since). 101 not read.
- code-check-shell.md: 0 headings read (no shell code in the diff). 77 not read.

Index, diff and changed files read from file.

What was run, in a detached worktree at HEAD (`/tmp/review-r3`, removed after): the bundles read with `readRDS()`; `vignette_rows_sort()` applied to every bundled feature table under `LC_COLLATE=C` and `en_US.UTF-8`; a saveRDS/readRDS round trip of a fresh `frs_db_query()`, `frs_watershed_at_measure()` and `frs_network()` result. Those three were read-only queries; nothing was written to any database.

## The mechanism

Round 1's three findings share one shape: **each fact the vignettes rest on is written twice, once where it is done and once where it is told, and nothing compares the two copies.** The shown `frs_network()` call was a hand copy of the call the script runs; the list of tables `vignette_points_load()` created lived in the callee while the cleanup lived in the caller; and the claim "sorts every read" lived in CLAUDE.md and a commit message while the sort sites lived in the scripts. The fixes repaired each pair. Where else the shape reaches, and what each check found:

| pair (told / done) | verdict |
|---|---|
| habitat-pipeline shown code / `data-raw/vignette_habitat_pipeline.R` | **diverges**: finding 1 |
| subbasin-query shown call and prose / the script's two `frs_network()` calls | **diverges**: finding 2 |
| fwa-network-query shown call / the script's call | diverges: the shown call omits `falls = vignette_falls_table()`, so a reader who runs it gets no falls to map (part of finding 2) |
| fwa-network-query shown `frs_habitat()` / `vignette_habitat_run()` | agrees (label differs by design) |
| subbasin-query shown falls `cols` / `vignette_falls_table()` | agrees, character for character |
| shown and run falls break source / `vignette_falls_source()` / habitat script's inline copy | agree (`working.falls`, `barrier_ind = TRUE`, `blocked`) |
| `docker/load.sh` column types / `vignette_points_load()` specs | agree (round 1) |
| `working.falls` already on a database / bundled `falls.csv` | agree only if the database was loaded from this CSV; the script reuses an existing table unchecked. Holds today (CSV unchanged on this branch); not raised |
| `vignette_habitat_run()`'s `working.streams_<label>` / `frs_habitat()`'s `.frs_working()` | agree under the default `fresh.schema_working`; a session that sets the option fails loudly at the read, not silently. Not raised |
| "sorts feature tables" claim / sort sites | holds: every bundled feature table is in `vignette_rows_sort()` order, and the order is the same under C and en_US collation (an `integer64`, `pq_ltree` or plain first key, ties broken in radix order) |
| `identical(readRDS(path), d)` change test / what `saveRDS()` writes | holds: an in-memory sf with `integer64` and `pq_ltree` columns from `frs_db_query()`, an AOI and an `frs_network()` list each round-trip `identical()` |
| prose numbers / bundles | inline `r` values throughout; the hard-coded ones (2 ha, 5.49%, 2 m, 1.5 m, 15%) are pinned by the hidden `params-check` chunk and the table chunk's `stopifnot()` |
| CLAUDE.md, NEWS, roxygen claims / code and logs | **three diverge**: findings 3 to 5 |

## Findings

- **[severity: fragile]** vignettes/habitat-pipeline.Rmd:240 — The walkthrough's shown code uses `lake_ha_min` (`ranges = list(lake_ha = c(lake_ha_min, 1e9))`), but no shown block defines it. It is set only in the hidden `params-check` chunk (lines 98-99, `include = FALSE`) and in the script (`data-raw/vignette_habitat_pipeline.R:87-92`). A reader who runs the shown blocks against their database gets `object 'lake_ha_min' not found` at the lake rearing step. (The blocks also leave out `conn`, `blk` and the measures, but the prose names those; `lake_ha_min` is a lookup into the rules YAML that the reader cannot infer from the text.) Fix: add the `Filter(...)$lake_ha_min` line to the shown parameters block at line 81.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: fragile]** data-raw/vignette_subbasin_query.R:3-5, vignettes/subbasin-query.Rmd:26-28 and 62-83 — The script header says it pulls everything "with one frs_network() call: streams, lakes, wetlands, fish observations, and the bundled crossings and falls", and the vignette says "in a single `frs_network()` call" and shows that call with `fish_obs` in its `tables`. The script makes two calls: the network call at line 97 without fish observations, then `frs_network(conn_obs, ...)` at line 106, where `conn_obs` can be the second `LAYERS_PG*` database. The header contradicts the code beneath it. The fwa-network-query vignette has the same gap the other way: it says "The query is one `frs_network()` call" (line 43) and shows one without `falls` (lines 51-55), while the script's call (`data-raw/vignette_fwa_network_query.R:38-43`) includes it and the map draws its falls. In both vignettes the shown call is no longer the one that produced the data. Fix: make the header say what the script does, and either show the calls the scripts run or say that the shown call is the one-database form.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: fragile]** R/frs_channel_width.R:78-81 (and man/frs_channel_width.Rd) — "Joining that maximum as the area column ... reproduces fwapg's widths: on the Bulkley group, 3,445 of 11,334 `MODELLED` rows match exactly and 10,649 lie within 5%." Two problems, both against `data-raw/logs/channel_width_317/summary.csv`:
  - "reproduces fwapg's widths" is contradicted by the same sentence: 70% of rows do not match exactly, and 685 are more than 5% off. What the log shows is reproduced is fwapg's *formula* (`fresh_equals_fwapg_formula` 11,334, `differs` 0). `research/fwapg_channel_width.md:39-40` says that and adds that why 70% of the stored values differ "is not measured". The previous text, "puts 94% of `MODELLED` rows within 5%", made no such claim.
  - "11,334 `MODELLED` rows" is the count of rows *with inputs* (`group_rows_with_inputs`). The Bulkley has 11,337 `MODELLED` rows (`modelled_rows`), and the research file says "11,337 MODELLED rows, 11,334 of them with both group-max inputs".
  
  Fix: say the join reproduces fwapg's area input and formula, and give the counts as "of the 11,334 `MODELLED` rows with inputs".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** CLAUDE.md:417 — "The setup chunk names its script." No vignette's setup chunk does. subbasin-query and fwa-network-query name it in a comment in their `data` chunk (lines 98 and 82), and habitat-pipeline only names it in prose (line 48), with no `# data from` comment in any chunk. This is the sentence the next contributor will follow, and `r-packages.md` (CLAUDE.md:3680) asks for the comment in the setup chunk.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** CLAUDE.md:420 (and NEWS.md:3) — "except `subbasin-query`'s road, forest service road and railway layers and its fish observations, which a `docker/` database lacks unless loaded with `--bcfishobs`" reads as if `--bcfishobs` supplies all four. It adds only fish observations (`docker/load.sh:136-148`; nothing in `docker/` loads `transport_line`, `ften_road_section_lines_svw` or `gba_railway_tracks_sp`). The script header (`data-raw/vignette_subbasin_query.R:20-29`) gets this right. NEWS.md:3's "Each is knitted live from data a `data-raw/` script builds against a database fwapg built" has the same gap: subbasin-query's road layers come from a database fwapg does not build. Fix: attach `--bcfishobs` to the fish observations alone.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked and found sound (no finding)

- Bundle claims: subbasin keymap holds `BULK` and `MORR` (Bulkley, Morice); every bundled fall is `barrier_ind = TRUE` (4, 21 and 4 rows); the habitat bundle's `agg` has the 5 crossings plus `subbasin_total`, sorted by `id`; all three habitat types are present in both habitat bundles, so every caption's colours are drawn.
- `frs_habitat()` (`workers = 1L` default) runs in-process, so `vignette_habitat_run()` uses the `load_all()` copy and not an installed daemon copy. Its cleanup (`<label>` streams and habitat tables) matches what `frs_habitat()` leaves on success (`R/frs_habitat.R:599-606`).
- `frs_classify(breaks =)` blocks at every break whatever its label, as the habitat script's comment says.
- No vignette or vignette script reads a `bcfishpass.*` table (grep).
- fwapg's `channel_width_modelled.sql` groups by `wscode_ltree, localcode_ltree, watershed_group_code` and takes `max(coalesce(area, 0)) + 1` over the lut's polygons. That matches the roxygen's description of the input ("per watershed group"), with fresh's poisson2021 `a_off = 1` supplying the `+ 1`.
- `frs_db_conn()`'s new example host is inside `\dontrun{}`.
- `vignette_rows_sort()` errors (`order.integer64: can only order one vector`) if bit64 is *attached*, because bit64 masks `order`. The scripts only load bit64 through RPostgres and never attach it, so they are unaffected. Noted only.
- The added lines carry no private host, port or tunnel reference.

## Triage (session, 2026-12-04)

All five fixed: the shown `lake_ha_min` definition added to habitat-pipeline's parameters block; the subbasin script header and vignette say two `frs_network()` calls and show the fish observation call on its own connection; fwa-network-query's shown call reads the falls; the `frs_channel_width()` paragraph says fresh equals fwapg's formula on every row and names the 11,334 rows as those with inputs; each vignette's setup chunk names its script; CLAUDE.md and NEWS say which layers a `docker/` database lacks.

## Enumeration ending the loop

Round 3's finding 2 sits inside the shown block round 1 fixed, so the loop ends on an enumeration of the mechanism's population: every non-evaluated ```` ```r ```` block in the three vignettes (8 blocks) compared line by line, whitespace-normalised, with its data script and `data-raw/vignette_shared.R`. Lines not found verbatim, 14 across 6 blocks, each checked: a named variable for the same value (`spawn_gradient_max`, `access_gradient_max`, `rule_lake[[1]]$lake_ha_min`), the same call piped rather than nested, `vignette_falls_table()` / `tbl_obs` for the same spec, and the shown `frs_habitat()` call's illustrative label and AOI string, which `vignette_habitat_run()` builds the same way. 0 of 8 blocks do something the script does not.
