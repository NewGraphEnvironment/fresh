# Task: frs_cluster() can count spawning on another river as upstream, at a mouth on a one-label watershed code (#428)

When a cluster starts within `confluence_m` (10 m) of its line's mouth, the upstream check also tries the parent stream, `subpath(cm.wscode_ltree, 0, -1)` (`.frs_cluster_up_pred()` in `R/frs_cluster.R`). A code of one label, such as `100`, has no parent: `subpath()` returns the empty code, and every code lies under it. `FWA_Upstream()` then returns TRUE for any segment that has a local code, on any river whose code sorts above. So a rearing cluster at the mouth of a line on a top-level river can be kept by spawning on another river in the same table.

## Decided at the gate

**The owner's answer, 2027-01-01** (issue body, "Answered at the plan gate, 2027-01-01"):

1. Should fresh stop crediting young-fish (rearing) habitat near the mouth of a big river because of spawning on a different river? **(a) stop.** A few stretches could lose their rearing mark in future runs, and fresh could differ there from bcfishpass. No existing map or table changes until link takes the new version and is run again. It can be undone by restoring the rule and running again.

Nobody approved this plan in the session that wrote it. These are mechanism, decided by the planning session on 2027-01-01:

- **The guard is one line in `.frs_cluster_up_pred()`**: `AND nlevel(cm.wscode_ltree) > 1`, after the measure test. That function writes the upstream check for both directions, for rearing and spawning clusters, and for known spawning, so no other statement changes.
- **It loses no spawning on the cluster's own river or that river's tributaries.** With an empty first code, the second call is TRUE only for a spawning row whose watershed code sorts above the cluster's and is not under it, which is another river or a placeholder. So it never was TRUE for the cluster's own line and tributaries, which come from the first call where they are found at all. Run on made-up rows on 2027-01-01 (`findings.md`). The exception would be one cluster that touches two rivers (segments within 1 m), since only its lowest segment is tested: none in LFRA, and phase 4 looks in the other six groups.
- **A parent code no stream carries is #438, not this plan** (found in review round 2, decided by the building session). The guard asks for more than one label, not for a parent stream: on the coast, among other places, no stream carries the parent code, and another river under it can still keep the cluster. The owner's answer was given on big rivers with a count of what it could move; there it is not known how many clusters the step keeps, and a group can hold many such rivers. The texts say where the step still runs.
- **The guard is not an argument.** Nobody asks for the unguarded answer, and an argument would have to be explained.
- **The link comparison shares its input.** Each bundle's LFRA tables are built once, up to the classified habitat, and the connectivity step then runs on two copies, one per fresh. A difference can then only come from the step, and it costs one build per bundle, not two.
- **The comparison also counts what the guard could reach**, since "no flag changed" says nothing if no cluster met the step.
- **The NEWS line is left to the merge**, as the backlog says. The PR body carries `Bump: patch`.

## Before anything connects to the local database

- [x] A province-wide build of link's `default` bundle was using the local fwapg when this was planned (2027-01-01), and needs it to itself until it has ended and its checks have passed. Look for the comment that says so on the link issue that tracks that build, or ask the coordinator. Until then run nothing there: no live test, no `confluence` section, no LFRA run, no suite, no `R CMD check` with a database set. What needs no database can go first: the guard, writing the tests, the frozen statements (phase 2) and the texts (phase 3).

## Phase 1: the guard and its tests (answer (a))

- [x] Read the owner's answer first: the last dated `### Answered at the plan gate` in the issue body. Record it under "Decided at the gate" and take the question out of "Open decisions". With no answer there, ask; where nobody can be asked, take the `If not answered` line and say so in the PR body. On (b), skip to "If the rule is kept" and do none of phases 1 to 4.
- [x] Tests first, on the synthetic fixture (`.bkt_seg()`), each in both directions (`direction` looped over `"upstream"` and `"both"`), and seen to fail on today's statement where marked. Clusters are on `blk = 1L`; every spawning row is at 0 m on a line of its own, `blk = 2L, y = 5000`. On the cluster's own line the downstream trace of `"both"` would find it by measure alone, whatever its code.
  In `tests/testthat/test-frs_connectivity_wsg.R`, calling `frs_cluster()` directly (`.clb_run()` only runs `"both"`):
  - a cluster on `100` from 0 m, the only spawning on `900.100000`: removed (fails today);
  - a cluster on `100` from 0 m, spawning on its tributary `100.500000`: kept;
  - a cluster on `100.300000` from 0 m, spawning on `100.500000`: kept, and the same cluster from 1,000 m: removed, which shows that only the parent step finds it.
  In `tests/testthat/test-frs_cluster.R`, beside the other `connect_extra` tests, because `.ce_extra()` and `.ce_cluster()` live in that file and no other can see them:
  - a cluster on `100` from 0 m, the only known spawning on `900.100000`, given through `connect_extra`: removed (fails today).
- [x] Add the line to `.frs_cluster_up_pred()`; correct its roxygen and that of `.frs_cluster_upstream()`.
- [x] `test-frs_cluster.R`, "upstream SQL includes FWA_Upstream and confluence check": also expect the `nlevel` line, with `fixed = TRUE` (it holds parentheses).
- [x] Prove the tests: take the line out, see the marked tests fail; replace `> 1` by `> 2`, see the `100.300000` test fail; put it back.
- [x] Run the whole of `test-frs_cluster.R`, `test-frs_connectivity_wsg.R`, `test-frs_habitat_connect.R` and `test-frs_bucket_connected.R`, one process each, side by side.

## Phase 2: the frozen statements (its own commit, straight after phase 1)

- [x] Record `tests/testthat/fixtures/sql_baseline_323.rds` again with `Rscript data-raw/sql_baseline_323.R`.
- [x] Show that the line is the only difference: removing it from the new record gives the old one, `identical()`, and it was added in exactly 7 places (1 each in `cluster_upstream_lfid`, `cluster_both_lfid`, `cluster_upstream_nolfid`, `cluster_both_nolfid`; 3 in `run_connectivity`). Put the output in `progress.md`.
- [x] Say why it changed in the headers of `data-raw/sql_baseline_323.R` (run line), `test-sql_baseline_323.R` (comment and test name, which say "before #323") and, where it says the same, `helper-sql_baseline_323.R`.

## Phase 3: the texts and the evidence script

- [x] `data-raw/fwa_upstream_checks_423.R`, section `confluence`: three expected values change (another river, and a placeholder, from TRUE to FALSE; spawning with no local code, from NULL to FALSE). Add two rows, both TRUE: spawning on `100.500000` for a cluster on `100`, and for one on `100.300000`, each at its mouth. Update the header. Run `Rscript data-raw/fwa_upstream_checks_423.R confluence` and commit the new `confluence.tsv`; the other logs are not run again.
- [x] `research/fwa_upstream_predicate.md`: the status line (decided in #428, guarded), the statement shown, the table, "Whether to guard the step is #428", and the fixture advice, which the guard makes unnecessary for this reason. The counts of segments stay: they say where the case is met. Name the version the guard holds from as the release after 0.68.1.
- [x] `frs_cluster()` help, `confluence_m`: the parent stream is tried only where the watershed code has one, so a cluster on a top-level river is never kept by another river.
- [x] `frs_habitat_connect()` help and `research/bcfishpass_known_habitat.md`: "Three differences no argument removes" are about known spawning. Say in its own sentence that the upstream check also leaves out the parent step on a one-label code, where bcfishpass's queries for bull trout, chinook, coho, steelhead and westslope cutthroat run it (its sockeye query has no such step), and correct the line there that describes the 10 m confluence check. Written as what fresh does, not as a fault in bcfishpass.
- [x] `data-raw/parameters_fresh.R` header ("as their load_habitat_linear_<sp>.sql runs them"); comments in `test-frs_connectivity_wsg.R` (above `.clb_run()`, and "the empty-`subpath` confluence boost") and `test-frs_cluster.R` (the note that points at it); the row in `research/README.md`.
- [x] Search again, since no test names them: `git grep -nE 'subpath|confluence|load_habitat_linear|[Tt]hree differences'` outside `planning/archive`, and read each hit on the cluster check. List the hits changed and left in `progress.md`.
- [x] `devtools::document()`; only `man/frs_cluster.Rd` and `man/frs_habitat_connect.Rd` change.

## Phase 4: link, before and after

- [x] Two checkouts of fresh (`main` and the branch), each installed in a library of its own, and a clean checkout of link's default branch (v0.129.3 or later; it asks for fresh 0.68.1 and gq 0.25.2). The link installed on this machine is older and is not used.
- [x] Write `data-raw/cluster_confluence_link_428.R`, modelled on `data-raw/habitat_extent_link_322.R`. For LFRA on link's `default` and `bcfishpass` bundles:
  - run link's own steps once with fresh `main`, in a schema of the script's own, in the order `lnk_pipeline_run()` has them: `lnk_pipeline_setup()`, `_load()`, `_prepare(conn_tunnel = conn)`, `_crossings()`, `_break()`, `_classify()`. Without `conn_tunnel` no dams table is made and `_crossings()` stops;
  - copy the streams, habitat and known-habitat (`user_habitat_classification`) tables to two schemas, and run `lnk_pipeline_connect()` on one with each fresh, each in its own R process, since a session holds one fresh;
  - compare every habitat row on `(id_segment, species_code)`.
  It writes only to schemas it created and drops them at the end. (`lnk_pipeline_setup()` also runs `CREATE SCHEMA IF NOT EXISTS fresh`, which does nothing here: it exists.) It names no stored schema of link's.
- [x] In the same script, count per species, on the classified input: clusters whose lowest segment has a one-label code and starts under 10 m; of those, how many the parent step answers TRUE for today; and how many of those the first call does not. The last number is the most clusters the guard can remove. Spawning here is what the check reads: the `spawning` column, and for bull trout on `bcfishpass` also the segments `.frs_known_segments()` marks, because that bundle passes known spawning to the upstream check for bull trout alone and does not write it to the column. (Its known table held no bull trout rows when this was planned.)
- [x] Look for clusters that could touch two rivers, in BARR, CHWK, FRCN, INKR, KISP and LSKE, one group at a time: pairs of stream lines within 1 m (`ST_DWithin`) whose first code labels differ, `999` left out. LFRA has none. Where there are any, name them in the research file and the PR body: there the guard could drop a real connection.
- [x] Run the two bundles side by side (each has its own schemas), after reading the machine's load and free disk. Commit the result as `data-raw/logs/cluster_confluence_428/`.
- [x] Judge it on `rearing`: no flag changes, or each changed flag is on a cluster at a mouth on a one-label code whose only spawning was on another river. Another column may change only for a species that also lost such a cluster, since the later checks read what the rearing check leaves (sockeye spawning, then the lake and wetland columns); list each. Anything else stops the build and is reported.
- [x] link's suite with `.github/scripts/link_tests.R run`, against fresh `main` and then the branch, against the local database, and `compare`. One after the other, and with no other run of link's suite on that database, because its live tests use fixed schema names. Each run takes link's checkout, the library, the matching fresh checkout and an output file outside link's checkout (a file inside it marks the checkout dirty and fails `compare`), with `R_LIBS` set to that library so child processes load the same fresh. Read the skip counts beside the failures: a stopped database reads as "0 failing".
- [x] File an issue in link to correct its two descriptions of the setting (`cluster_confluence_m` and `cluster_spawn_confluence_m` in `inst/extdata/configs/dictionary_parameters_fresh.csv`, which its configs README is built from), to be taken when link moves its fresh pin.

## Phase 5: whole-package checks

- [x] Side by side: the full suite against the local fwapg, `lintr` per file against `main`, and `pkgdown::check_pkgdown()`; then `R CMD check`.
- [x] Batch 31's members in `planning/backlog.md` are ticked by the merge, so not here.

## If the rule is kept (answer (b), in place of phases 1 to 4)

Not taken: the owner's answer was (a).

- `frs_cluster()` help, `confluence_m`: on a watershed code of one label the step can count spawning on another river in the table.
- `research/fwa_upstream_predicate.md` and `research/README.md`: decided in #428, kept for parity with bcfishpass; no longer open.
- `devtools::document()`. No statement, test or frozen record changes, and link needs no comparison.

## Validation

- [x] Tests pass
- [x] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

How each change is proved: the guard by tests that fail without it in both directions; that it takes nothing real away by the `100.300000` and `100.500000` tests; that no other statement moved by the record compared with the line removed; that link's outputs hold by the LFRA comparison, with the count of clusters the guard could reach, and by link's suite.
