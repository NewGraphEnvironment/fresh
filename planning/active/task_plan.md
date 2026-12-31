# Task: Re-verify research/fwa_upstream_predicate.md (#423)

**If we do it:** the file says what `FWA_Upstream()` does as installed today. **If we never do:**
the next test fixture built from it can rest on a rule the function does not follow. One sentence
in the file is wrong (the 8-argument call does not fall back to the 4-argument rule across blue
lines), a second is wrong too (a one-label code near a mouth does occur in real data), and the
longer form was probed, never read.

This is move 23 of `planning/backlog.md`; batch 29 there is the plan's source. It is a one-issue
move, so no member re-check applies.

## Decided at the gate

No gate was held in the pane; these are mechanism choices made by the planning session
(2026-12-30), and none changes stored data or what a run classifies.

- **No behaviour changes.** `R/utils.R` takes a comment edit alone. Whether to guard the
  confluence step of `frs_cluster()` is #428's to decide; the research file names it there.
- **One script re-derives the file**, `data-raw/fwa_upstream_checks_423.R`, shaped like
  `data-raw/fwa_downstream_counts_399.R`: it connects through `FRESH_PG*` (the `docker/`
  container by default) with explicit arguments, creates session temp tables only, and logs to
  `data-raw/logs/fwa_upstream_423/`, so the next re-verification is a rerun.
- **The confluence case is evaluated through `.frs_cluster_up_pred()` itself** on made-up rows,
  so the row cannot drift from the statement fresh writes. No `frs_cluster()` run is repeated:
  #428 records that one.
- **Behaviour is described neutrally**, as what the installed function does and what fresh's
  statements get from it.
- **No NEWS line or version change on the branch**; `/gh-pr-merge` writes the release.

## Phase 1: one script measures every row and count

- [x] `body` section: save the installed 4-, 10- and 11-argument definitions of `FWA_Upstream()`
      to `fwa_upstream_body.sql` and of `FWA_Downstream()` to `fwa_downstream_body.sql`, with the
      database image or version they were read from (review: the downstream forms are read too,
      since Phase 4 states what they return)
- [x] `truth` section, 4-argument form: the three rows the file has; a second segment with no local
      code; the branch for unequal codes, with the same pair of codes on both segments (TRUE, where
      the longer form on another line is FALSE) and a tributary above the local code (review)
- [x] `truth` section, 8-argument form: the three same-line rows the file has; two blue lines on
      one pair of codes, codes equal and codes different; equal codes with the other line on the
      same watershed code and a different local code (TRUE); a tributary below its own mouth; a
      tributary at, under and above the local code where the codes differ; a side channel with a
      larger local code; the same line, below in measure with a larger local code (TRUE where the
      codes differ); a missing local code on the first segment (FALSE, same line included) (review)
- [x] `truth` section, the last two arguments: `include_equivalents` both ways, each with the
      second segment below, at and above the measure within `tolerance`; `tolerance = 0`, where a
      segment counts as upstream of itself; the file says `frs_barriers_minimal()` passes 1 m by
      default, not the function's 0.001 (review)
- [x] `truth` section, both directions for `CLAUDE.md`'s note: for placeholder (`999`) and unmapped
      rows, the 4-argument and measure forms of both functions. Say which side of each row is the
      placeholder or unmapped one, and take "another line" as two cases, a tributary and the same
      watershed code, which answer differently (review)
- [x] `confluence` section: `.frs_cluster_up_pred()` evaluated for a cluster on `100` at 0 m, on
      `100` at 1,000 m and on `100.300000` at 0 m, each against spawning on `900.100000`; for the
      first, also a spawning row with no local code and one with local code `050` (neither TRUE);
      and the placeholder code on both codes (`999.1` in the review;
      the script uses the network's own) (review)
- [x] `counts` section, by these predicates on `fwa_stream_networks_sp` (review):
      segments `nlevel(wscode_ltree) = 1 AND downstream_route_measure < 10`, and their groups;
      connectors add `edge_type = 1450`; off the main line adds
      `blue_line_key <> watershed_key`; no local code adds `localcode_ltree IS NULL`; a group
      where another river sorts above has a row `o` with `o.wscode_ltree > w`,
      `NOT o.wscode_ltree <@ w` and `NOT o.wscode_ltree <@ '999'`; the placeholder count is the
      groups where only a `999.*` code does
- [x] Run it against a local fwapg and commit the logs; where a number differs from the one in
      `planning/backlog.md` (3,754 segments, 35 groups, 3,456 connectors, all but 3 off the main
      line; BARR, CHWK, FRCN, INKR, KISP, LFRA, LSKE), say why in `findings.md` and use the
      measured one

## Phase 2: did any test fixture rely on the wrong sentence

The review narrowed this: the old sentence is about the measure form, which only
`frs_cluster()` upstream or both (so `frs_habitat()` and `frs_habitat_connect()` too),
`frs_barriers_minimal()` and `frs_network_features()` upstream call (the last added at Phase 2). A fixture that reaches only the 4-argument form cannot have relied
on it. And where a fixture's local codes differ from its watershed codes, "two blue lines share
both codes" misses pairs, so the test is whether the two forms disagree.

- [x] List every fixture that carries watershed codes and reaches those callers: the
      `.bkt_seg()` calls, the helpers, the inline temp tables in the test files and
      `tests/testthat/fixtures/`
- [x] For each, evaluate both forms on every ordered pair of rows on different blue lines and list
      the pairs where `coalesce(x, false)` differs
- [x] For each such pair, say whether an expected result rests on it; record the verdict per file in
      `findings.md`
- [x] A fixture that did rely on it is reported and filed as its own issue, not rewritten here

## Phase 3: rewrite the research file from the logs

- [x] Header: new `**Verified:**` date; `**Issues:**` #242, #423, #428; produced by the script and
      its logs; status no longer says the longer form was only probed
- [x] 4-argument section: keep what the rows hold, and check the sentence on the clause
      `.frs_distance_filter()` carries beside its call against the function as it is now
- [x] 8-argument section, from the 11-argument body's text: the call chain (8 arguments reach the
      10-argument form, which calls the 11-argument one); the outer test that the second code lies
      under the first; what it does where the first segment's two codes are equal and where they
      differ; the same-line measure test with `include_equivalents` and `tolerance`; the
      distributary exclusion; a missing local code on either side
- [x] Replace "Across blue lines the 8-arg form falls back to the ltree rule above, equality
      included"; keep the tributary-below-its-own-mouth sentence; say what Phase 2 found about
      fixtures
- [x] Confluence section: match the quoted statement to `.frs_cluster_up_pred()`; correct "a
      synthetic fixture rather than in production" with the counts and groups, as a count of
      segments that pass the measure test, not of clusters reached; correct the paraphrase of what
      is left of the test with an empty first code: the second watershed code sorts above the
      cluster's and is not under it, **and its local code sorts above the cluster's code** (a row
      with none gives NULL) (review); name #428 as where a guard is decided
- [x] A short section on missing and placeholder codes in both directions, from the truth rows,
      consistent with `research/fwa_downstream_walk.md` (review)
- [x] The file's row in `research/README.md` agrees with the file

## Phase 4: the two places that repeat "never returned"

- [x] `CLAUDE.md`, "Stream guards": reword "Placeholder / unmapped segments are never returned by
      `fwa_upstream` / `fwa_downstream` anyway" to what holds for each form, from the truth rows
- [x] `R/utils.R`, the roxygen comment on `.frs_stream_guards()`: the same correction, comment
      only; confirm the parsed code of the file is identical before and after
- [x] Search for any other copy of the sentence (`git grep`), outside `planning/`

## Validation

- [x] Every truth-table row and count in the research file is in a log the script wrote
- [x] The script reruns and leaves the logs unchanged apart from any run stamp
- [x] The research-file check no longer flags the file (age, words, issue sections)
- [x] Tests pass (`test-utils.R`, and the cluster and connectivity files against a local fwapg:
      set `PGHOST`, `PGPORT`, `PGDATABASE`, `PGUSER` and `PGPASSWORD` to it inside R before
      connecting, since `frs_db_conn()` would otherwise follow the environment) (review)
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion
