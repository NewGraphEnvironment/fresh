## Checklist read

- `code-check-infra.md`: in full.
- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under `## Mechanisms`, and "Documentation Staleness"; 24 other H3 headings not read beyond the index.
- `code-check-r.md`: 2 headings read ("Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it"; "An `information_schema` lookup by the literal table name misses what Postgres resolves"); 137 not read beyond the index.
- `code-check-shell.md`: 1 heading read ("`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`"); 77 not read beyond the index.
- `code-check-spatial.md`: 3 headings read ("FWA `upstream_route_measure` misses the next segment's start"; "A relation between FWA watershed codes is not a place"; "FWA main flow is not edge type 1000 alone"); 100 not read beyond the index.
- index, diff and changed files read from file.

## Clean
No issues found.

## What was derived again, and how

No habitat run was made: it writes tables. Batch 26's accessibility claims were derived by read-only selects that repeat the finder's vertex walk and the classifier's access test, not by running `frs_habitat()`.

The two passages round 1 reworded:

- **Batch 26, "Done when".**
  - `frs_habitat("ADMS")` picks BT, CH, CO, RB and SK. The break classes it derives are 0.0249, 0.0449, 0.0549, 0.0849, 0.1049, 0.15 and 0.25. A `gradient_NNNN` label blocks at or above the species' limit: 0.25 for BT (and RB), 0.15 for CH, CO and SK. Naming BT alone is right, since the sentence does not say it is the only one.
  - The window is 100 m: `frs_habitat()` leaves `distance` at the finder's default.
  - The finder's own vertex query was run for all 7 ADMS falls, over the fall's line up to the fall and over every main-line blue line in the group that `fwa_upstream()` puts below it. Steepest below 356242028 at 1707 m: 0.2363. Below 356333292 at 2115 m: 0.1645. The other five have 0.25 or more below them, on their own line. All 7 have 0.15 or more. The rivers further down reach 0.0835 at most, outside Cayenne Creek, so nothing downstream changes the answer.
  - On 356242028 the 25 % stretch starts at 1758 m, above the fall, so the segment that starts at 1707 m is not blocked by it.
  - Both falls sit more than 1 m inside their stream segment, so each one splits it. The piece above starts at exactly 1707 and 2115 in the cut geometry, so the `<=` test against the rounded break holds.
  - A source with no label writes NULL, which never blocks; no other break source is in the call. So the check fails when the label is missing, as the batch says.
- **The `**Verified:**` paragraph, calls read.** A separate parse of the tracked R files, help examples, and R chunks in Markdown and R Markdown, with the stated exclusions, gives 1,916 `frs_*()` calls and one with an argument its function lacks: `docker/README.md`'s `falls`. (345 of the 1,916 are calls to test helpers, which have no function in the package to compare with.)

The rest of `planning/backlog.md`:

- Batch 26: the call stops with the quoted message at 0.67.0; 3,294 falls, all `barrier_ind` true, 7 in ADMS; the bundled rules ask for no near-river pair; nothing under `R/` creates a schema; the run leaves the two named tables. The schema lists match `db/schema.sql` on `newgraph` and upstream, `load/pcic_schema.sql` (run by `load.sh` on `newgraph`), `docker/load.sh` and bcfishobs's first schema file. "Connect from QGIS" repeats one wrong name. A builder who follows the batch ends with a working call and a check that can fail.
- Batch 27: the export checks `models` and calls the internal; the one call in `R/` passes `"cw"`, `"mad"` or both. The Touches line covers every file that names the internal outside logs and `planning/`. In `test-link_exports.R` the checks after the comparison do not use the internal. Read at every link tag from v0.67.0: v0.67.0 to v0.115.0 take the internal and `.frs_habitat_models()`, v0.115.1 onward neither. The knowledge package's `main` is 0.23.3 and still takes the internal; it has no open pull request, and NewGraphEnvironment/knowledge#531 is open.
- Waits: NewGraphEnvironment/fwapg#60 and NewGraphEnvironment/fwapg#36 are open, and `newgraph`'s lookup load still tests with `ST_Intersects`.
- Lanes: only moves 13, 20 and 21 are open. None waits on another, and each wait is in its row. Move 13's files and move 20's do not overlap.
- 15 open issues, all placed or #417; no open pull request in fresh.
- `backlog_edits.py`, run on a copy of `origin/main`'s file, gives `planning/backlog.md` byte for byte and refuses a second run with exit 1.

`task_plan.md`, `findings.md` and `progress.md`: no statement contradicts `planning/backlog.md` or claims a step that was not done. The boxes still open are the review, push and archive steps.

Private text in the added lines: searched for home paths, host names, network addresses and private repository names; none found.
