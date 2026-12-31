# Findings — Re-verify research/fwa_upstream_predicate.md (#423)

## Issue context

**If we do it:** the file says what `FWA_Upstream()` does as installed today. **If we never do:** the next test fixture built from it can rest on a rule the function does not follow.

The research-file check flags the file for age alone: 488 words, verified 2026-10-28. It also says the longer form was "not read, only probed".

Read on 2026-12-28 against a local fwapg:

- **One sentence is wrong.** "Across blue lines the 8-arg form falls back to the ltree rule above, equality included." Two segments on different blue lines with the same codes (`100` / `100` on both) return FALSE. The function leaves that case out on purpose, in a clause commented "exclude distributaries with equivalent codes and different blkeys".
- The rows of both tables in the file still hold, and so does the sentence on a tributary below its own mouth.
- The call with eight arguments reaches a 10-argument function, which only calls an 11-argument one. The rule is in the 11-argument body.

- [ ] Read the 11-argument body, and say what it does where `localcode` and `wscode` differ, which the file does not cover for this form.
- [ ] Correct the sentence above, and check whether any test fixture relied on it.
- [ ] Check the third section against `.frs_cluster_up_pred()` in `R/frs_cluster.R`, which now holds the statement it quotes. Say whether a one-label code below the confluence distance can occur in real data.
- [ ] A new `**Verified:**` date, and the row in `research/README.md`.

## Added by the backlog sweep of 2026-12-30

This is move 23 of `planning/backlog.md`; batch 29 there is the plan's source.

- The third task's question is answered: a one-label code within 10 m of a mouth does occur in real data, on 3,754 segments in 35 watershed groups (2026-12-29). The file's sentence that it is met "in a synthetic fixture rather than in production" is wrong too.
- In 7 of those groups the confluence step of `frs_cluster()` can reach another river. #428 is where fresh decides whether to guard it; this issue corrects the file only.
- None of the 144 `.bkt_seg()` calls in the tests puts two blue lines on one code. Fixtures built another way are still to be read.

## Exploration (2026-12-30, planning session)

Read from a local fwapg (`pg_get_functiondef`), read-only:

- Three `fwa_upstream` signatures: 4, 10 and 11 arguments, all `LANGUAGE sql`. The 10-argument one
  passes its measure twice to the 11-argument one, so an 8-argument call has
  `upstream_route_measure_a = downstream_route_measure_a`.
- 11-argument body: `wscode_b <@ wscode_a` outside everything, then a `CASE` on
  `include_equivalents` and on whether the first segment's two codes are equal. `ELSE FALSE`.
  `include_equivalents` changes only the same-blue-line arm. The distributary exclusion is in the
  equal-codes arms only; where the codes differ, a same-code segment on another blue line needs a
  strictly larger local code.
- Where the codes differ, the tributary arm does not read the second segment's local code. The
  4-argument form does, and accepts an equal local code on the same watershed code (`>=`).
- Probed: `100`/`100` on two blue lines gives FALSE (8-argument) and TRUE (4-argument). A second
  segment with no local code (`100`/`100.2` to `100.3`) gives TRUE and NULL. `FWA_Downstream()`,
  same blue line, second segment with no local code, gives TRUE (8-argument): the same-line
  arm reads no code. So "never returned" in `CLAUDE.md` and in the comment on
  `.frs_stream_guards()` does not hold for the measure forms.
- `fwa_stream_networks_sp`: 328,961 rows with no local code, 208,189 placeholder rows, 37,416 of
  them with a local code.
- Callers of `.frs_stream_guards()` apply it to their queries, so the wrong comment changes no
  result; only the text is wrong.

## Phase 1 (2026-12-30, Vancouver)

- `data-raw/fwa_upstream_checks_423.R` on the local fwapg (PostgreSQL 17.5, PostGIS 3.5.2):
  90 truth rows and 7 confluence rows matched the values read off the bodies before the run.
- Every number in `planning/backlog.md` held: 3,754 segments, 35 groups, 3,456 connectors,
  3,751 off the main line, BARR CHWK FRCN INKR KISP LFRA LSKE.
- "Groups where only a placeholder code sorts above" has two answers. By the watershed code
  alone it is 28 (every group of the 35 but the 7). Asking the second local code to sort above
  the cluster's code too, which the statement does, it is 14, the figure the plan review gave.
  The script's first run stopped on the difference; both are logged.
- Asking the local code too leaves the 7 groups unchanged.
- Every placeholder row carries one watershed code (`999.999999...`, 21 labels); its local code
  is that code or none. So a placeholder row has no tributary of its own.

## Phase 2: did a fixture rely on the wrong sentence (2026-12-31 UTC)

**No.** Method: the whole suite against the local fwapg with `NOT_CRAN=true` and a `trace()`
on `.frs_cluster_upstream()`, `.frs_cluster_both()`, `frs_barriers_minimal()` and
`frs_network_features(direction = "upstream")`, comparing the measure and 4-argument forms on
every cross-blue-line pair of the tables each call read. A runtime list, so it holds what
reached a caller and not what a reading of the test files would have guessed.

The plan's list of callers missed `frs_network_features(direction = "upstream")`, which
writes the measure form with `include_equivalents` and a tolerance of 1.

| file | pairs that differ | verdict |
|---|---|---|
| `test-frs_cluster.R` synthetic (`.bkt_seg()`, `.ce_*`) | none | does not rely |
| `test-frs_connectivity_wsg.R`, `test-frs_habitat_connect.R` | none | does not rely |
| `helper-habitat_extent_322.R`, `test-habitat_extent_322.R`, `test-habitat_key_322.R` | none | does not rely |
| `test-frs_barriers_minimal.R` | none | does not rely |
| `test-frs_cluster.R` live ADMS test | yes | asserts `n_after <= n_before` only |
| `test-frs_habitat.R`, `test-frs_habitat_classify.R`, `test-frs_habitat_schema.R`, `test-habitat_exits_85.R`, `test-habitat_key_322_pipeline.R`, `test-habitat_partition_293.R` (live ADMS runs) | yes | counts, schemas, keys and run-against-run comparisons; no expected value derived from the pair |
| `test-frs_network_features-{local,live}.R` | not compared (millions of rows) | local: compare result modes; live upstream: assert only shape and that ids come back |
| `test-sql_baseline_323.R` | no rows (mocked connection) | frozen SQL text |

"Differ" is on whether the answer is TRUE. Every such pair (all from real segments) is TRUE
in the measure form and not in the 4-argument one, with no local code on the second segment.
FALSE against NULL was not counted. Calls inside `frs_habitat(workers = 2)` daemons, on
real segments, were not seen by the probe. None is the case the old sentence
got wrong (one pair of codes on two lines). Nothing filed.

The probe broke two tests of its own (`direction` is required; the frozen SQL, which recorded
the probe's query through the mocked `dbGetQuery`); both files pass without it.

## Code-check (branch)

- 569 rows of the network have a local code that is not under the watershed code; 172 segments
  are upstream of themselves at the 8-argument defaults, all among them. This corrects the
  Exploration note that a same-code segment on another line always needs a larger local code.
- `.nr_sideline()` (`helper-near_river.R`) holds a pair the two forms answer differently; no
  caller of the measure form reads that fixture.
- Cut from the research file rather than reworded a third time, for the owner: which queries
  drop placeholder and no-local-code rows through `.frs_stream_guards()` (only on FWA's stream
  table, not under `include_all = TRUE`, and not in `frs_waterbody_network()`, which has no
  guard); and the claim that no synthetic fixture holds a differing pair.

- The probe script of Phase 2 is `probe_423.R`, beside this file.
- Seen while running the research file check, outside #423: `research/fwa_downstream_walk.md`
  (verified 2026-10-21) and `research/fwa_fetch_determinism.md` (verified 2026-10-31) are
  flagged for age.
