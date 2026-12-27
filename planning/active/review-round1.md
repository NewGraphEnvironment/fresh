## Checklist read

- `code-check-infra.md`: in full.
- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under `## Mechanisms`, and "Documentation Staleness"; 24 other H3 headings not read beyond the index.
- `code-check-r.md`: 3 headings read ("A `skip_if_not()` skips only its own `test_that()` block"; "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it"; "Rscript reads a script as it runs, so never edit a script while a run of it is in flight"); 136 not read beyond the index.
- `code-check-shell.md`: 2 headings read ("`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`", "`gh` CLI" in part); 76 not read beyond the index.
- `code-check-spatial.md`: 2 headings read ("A point on a polygon edge can test outside on arm64 and inside on amd64", "A name is not a key: `GNIS_NAME` matches features all over BC"); 101 not read beyond the index.
- index, diff and changed files read from file.

## Findings

- **[severity: bug]** planning/backlog.md:300 (the same text in planning/active/backlog_edits.py, batch 26) — The "Done when" of batch 26 cannot be met for three of the five species the run classifies, and the text does not say so. It asks that the segment just above an ADMS fall "reads not accessible, which it does not when the label is left out", on a fall "with no steeper barrier below it". Accessibility is per species: the bundled `access_gradient_max` is 0.25 for BT and RB, and 0.15 for CH, CO and SK, the five species `frs_habitat(conn, "ADMS")` picks. All 7 ADMS falls have a gradient of 15 % or more below them on their own stream, so for CH, CO and SK the segment above every one of the 7 reads not accessible with the label and without it. Only two falls separate the two runs, and only for BT and RB: blue line 356242028 at 1707 m (steepest below it 23.6 %) and 356333292 at 2115 m (16.4 %). The other five have 25 % or more below. "Steeper" names nothing to compare with, and read as "no gradient barrier below" it selects no fall at all. A builder who checks coho, or takes another fall, sees the same answer in both runs and either cannot finish or reads the correct fix as broken. Say: for a species with a 25 % access limit (BT), on one of those two falls. Measured with read-only selects on a local fwapg, two ways: gradient over the 100 m upstream of each vertex on each fall's own line, and stored gradient barriers of 15 % and up, on the line and on the lines downstream of it.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** planning/backlog.md:25 (the same text in planning/active/backlog_edits.py, `VERIFIED`) — "every `frs_*()` call in the tracked scripts, examples, vignettes and Markdown files read for an argument its function does not have (1,916 calls, #415's the only one)" is false as written. `planning/active/findings.md` records that `planning/`, `research/`, `NEWS.md`, `inst/issues/` and logs were left out; the backlog sentence drops that. Those are tracked Markdown files, and they hold such calls: parsing every R code block in the tracked Markdown finds at least 42 more, 38 in `inst/issues/design-habitat-models.md` (for example `frs_break()` with `aoi`, `type` and `schema`) and 4 in archived plans. Outside the left-out paths the claim holds: the same parse finds only `docker/README.md`'s call. A later pass that trusts the sentence takes the design file as checked. Name the exclusions in the sentence.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Claims checked and held

Batch 26:
- The README call stops with `unused argument (falls = "working.falls")` (run from the source tree); `break_sources` replaced `falls` (NEWS, #70).
- A source with no label writes `NULL::text`, and `.frs_access_label_filter()` never blocks on NA. `label = "blocked"` matches the default `label_block`.
- `falls.csv`: 3,294 rows, `barrier_ind` TRUE on all, 7 in ADMS.
- With no targets the run leaves `<schema>.streams_adms` and `<schema>.streams_adms_habitat`; the breaks and gradient tables are dropped, and the bundled rules ask for no near-river pair, so no third table is left. It returns one row per job.
- Nothing under `R/` creates a schema. The option names the scratch schema for every table the run builds.
- The schema lists: `db/schema.sql` creates the same six on `newgraph` and on upstream's `main`; `pcic` comes from `load/pcic_schema.sql` on `newgraph` alone; `load.sh` creates `working`, and `whse_fish` in stage 4; bcfishobs's first schema file creates `bcfishobs`. Nothing the loader runs creates `bcfishpass_ref`, `cabd` or `fresh`. "Connect from QGIS" repeats only `bcfishpass_ref` of the three.
- `docker/load.sh`'s closing message prints a connection and no `frs_habitat()` call.
- An existing database can lack `working.falls` (seen in one).

Batch 27:
- The export checks `models` and calls the internal, which holds the code; the one call in `R/frs_habitat_classify.R` passes `"cw"`, `"mad"` or both; `R/utils.R` names the internal in a help comment. The Touches line covers every file outside logs, `planning/` and generated help that names the internal.
- In `test-link_exports.R` the checks after the comparison are in the same test and do not call the internal.
- knowledge's `main` is 0.23.3, takes the internal at `R/compare_rules.R` line 162, and has no open pull request; #531 is open. Its `fresh` entry is a floor, not a pin. The code search finds no other taker outside fresh.
- link: read at every tag, v0.67.0 to v0.115.0 take the internal and v0.115.1 onward do not; every one that takes it also takes `.frs_habitat_models()`, which fresh 0.67.0 removed.

The rest of the file:
- 15 open issues, and each is placed or is #417. No pull request is open.
- NewGraphEnvironment/fwapg#60 is open, and `newgraph`'s load script still uses `ST_Intersects`. NewGraphEnvironment/fwapg#36, which the #265 single waits on, is open.
- Lanes, `waits on` and the tracks list agree with the Moves table and the issue labels. Move 13 touches no file moves 20 or 21 touch.
- `backlog_edits.py`, run on a copy of the file at the parked commit, gives the committed `planning/backlog.md` byte for byte, and refuses a second run with exit 1.
- Private text in the added lines: searched for home paths, host names and private repository names; none found.
