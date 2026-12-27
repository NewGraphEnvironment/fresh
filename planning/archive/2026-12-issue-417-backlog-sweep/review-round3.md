## Checklist read

- `code-check-infra.md`: in full.
- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under `## Mechanisms`, and "Documentation Staleness"; 24 other H3 headings not read beyond the index.
- `code-check-r.md`: 4 headings read ("A `skip_if_not()` skips only its own `test_that()` block"; "`deparse(body(f))` excludes formal defaults, so a body scan cannot see a default"; "An `information_schema` lookup by the literal table name misses what Postgres resolves"; "A database driver's value is not a base R type — and it fails twice"); 135 not read beyond the index.
- `code-check-shell.md`: 2 headings read ("`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`"; "Reading a file line-by-line drops the last line without a trailing newline"); 76 not read beyond the index.
- `code-check-spatial.md`: 3 headings read ("FWA `upstream_route_measure` misses the next segment's start"; "A relation between FWA watershed codes is not a place"; "FWA main flow is not edge type 1000 alone"); 100 not read beyond the index.
- index, diff and changed files read from file.

## Clean
No issues found.

## The mechanism, and where it reaches

Both round 1 findings are one shape: a sentence in the backlog file wider than the measurement behind it (a scope whose exclusions were dropped, an acceptance clause nobody tried against the data). The places in the added text it reaches are each quantifier and count in the `**Verified:**` paragraph, batches 26 and 27, the two Order rows and the Lanes paragraph, and each "Done when" clause. Each was derived again.

No habitat run was made, since it writes tables. The accessibility claims rest on read-only selects and on reading the code.

- **Verified paragraph.** A separate parse of the tracked R files, help examples and R chunks, less the stated exclusions, gives 1,916 `frs_*()` calls and one bad argument, `falls` in `docker/README.md`; no chunk failed to parse, and no other tracked file type holds such a call. 15 open issues; no open pull request. Both fwapg issues are open, and `newgraph`'s lookup load still tests with `ST_Intersects`.
- **Batch 26, "Done when"** (reworded in round 1).
  - `frs_habitat("ADMS")` picks BT, CH, CO, RB and SK, with access limits 0.25, 0.15, 0.15, 0.25 and 0.15.
  - Steepest 100 m below each of the 7 falls, on its own line: 0.3154, 0.7162, 0.2363 (356242028), 0.4540, 0.3185, 0.1645 (356333292) and 0.4562. On the lines further down in the group the largest is 0.1645. So only the two named falls have nothing at 25 % or more below them, and all 7 have 15 % or more.
  - The finder's own statement, run as a select over the two lines, puts the nearest breaks at 1508 m and 1758 m around the first fall, and at 1778 m and 2322 m around the second. Neither fall has a break within a metre of it, both sit more than 1 m inside their stream segment, and the geometry cut there starts at exactly 1707 and 2115. The segment above therefore starts at the fall's rounded measure, and the `<=` access test blocks it.
  - A source with no label writes NULL, which never blocks, so leaving the label out does change the answer for BT.
- **Batch 26, the rest.** The call stops with the quoted message. 3,294 falls, `barrier_ind` true on all, 7 in ADMS. The run drops its breaks and gradient tables and leaves the two named ones; the bundled rules ask for no near-river pair. The scratch schema, the option and the `falls` table agree with each other: the option moves every table the run builds, the break source names its own schema, and nothing under `R/` creates one. The two runs share the scratch tables, so each is read before the next.
- **Batch 26, schemas.** `db/schema.sql` creates the same six on `newgraph` and upstream; `load/pcic_schema.sql`, which `load.sh` runs, is on `newgraph` alone; `docker/load.sh` creates `working`, and `whse_fish` in stage 4; bcfishobs creates `bcfishobs`. Nothing creates `bcfishpass_ref`, `cabd` or `fresh`. The bcdata tool stage 4 calls can also add its own `bcdata` log schema. The batch does not list it, and no instruction depends on it, since the README names only a subset.
- **Batch 27.** The export checks `models` and calls the internal; the one call in `R/` passes `"cw"`, `"mad"` or both. The Touches line covers every file that names the internal, outside logs, `planning/` and the NEWS history. The checks after the comparison in `test-link_exports.R` do not use it. The knowledge package's `main` is 0.23.3, still takes it at `R/compare_rules.R` line 162, and has no open pull request. Read at every link tag: v0.67.0 to v0.115.0 take it, each also taking `.frs_habitat_models()`; v0.115.1 onward, tests included, do not.
- **The bare `#531` in batch 27** follows the qualified reference in the same paragraph. The backlog script does not read it as a placed issue: asked about 531 on a copy of the file, it still answers unplaced.
- **Lanes, read whole.** Moves 13, 20 and 21 are the only open rows; none waits on another, and each wait is in its row. The three letters it explains are the ones open moves carry (A, B, D); C is on one merged move only. Nothing in it speaks of a merged move any more.
- **Issue bodies.** NewGraphEnvironment/fresh#415's added section and #414's wait line agree with batches 26 and 27. NewGraphEnvironment/knowledge#531 is open, and says NewGraphEnvironment/fresh#414 starts once it is closed. #414 asks to drop the whole comparison test, where batch 27 keeps the checks after the comparison; the batch says so and is the narrower instruction.
- **`backlog_edits.py`.** Run on a copy of the file at the parked commit it gives the committed `planning/backlog.md` byte for byte; a second run refuses with exit 1 and leaves the copy unchanged. `origin/main` has not moved since.
- **`task_plan.md`, `findings.md`, `progress.md`.** The placed count adds to 15, the cited line numbers hold, and no box is ticked for a step not done.
- **Private text in the added lines.** Searched for home paths, host names, network addresses and private repository names; none found that this pass wrote.
