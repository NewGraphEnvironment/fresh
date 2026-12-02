# Code check, round 3: `git diff origin/main...HEAD` (#333)

## Checklist read

- code-check-infra.md: in full.
- code-check.md: the prose of all fourteen H3s under `## Mechanisms`, with table rows and evidence blocks skipped. That is "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "A fix lands in one of two callers that share a harness", "Restore the bug and prove the guard fires", "A shared working tree, and what generators leave in it", "A wrapper's exit is not the work", "Zero-length, empty, and unset are three different things", "The probe is broken before the world is", "Written data outlives the fix", "Serialization loses meaning silently" and "One fact derived twice". The stand-alone rules, Security and Spreadsheets/PDF were read from the index only.
- code-check-r.md: 7 headings read: "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "A database driver's value is not a base R type — and it fails twice", "`expect_gt()` and friends take no `info` argument", "testthat counts an uncaught error under `error`, not `failed`", "A `skip_if_not()` skips only its own `test_that()` block", "`sprintf("%g", x)` writes `Inf` and `NA` into SQL as bare words, which Postgres reads as column names" and "Under `R CMD check`, tests run from a temp dir against the INSTALLED package". The other headings were not read; they name tools this diff does not use.
- code-check-spatial.md: 4 headings read: "FWA `upstream_route_measure` misses the next segment's start", "FWA main flow is not edge type 1000 alone", "FWA lookup area follows watershed codes, so side channels get the river's" and "A relation between FWA watershed codes is not a place". The others were not read.
- code-check-shell.md: no heading read. The diff holds no shell code.

## The mechanism

Rounds 1 and 2 and this round's findings share one assumption: **a property seen on one case, or on one subset, is stated as true of the whole population the sentence names, and that population was never enumerated.** Round 1 stated two groups' overlap size as the database's. Round 2 named the best-known no-row cause as the only one, and a sample's edge types as the set. This round finds the same move four more times:

- the fixture line's behaviour is stated as `fwa_downstream()`'s;
- overlaps whose two segments share codes are stated as all overlaps ("joins twice");
- the known no-row causes are again listed as if complete;
- a point exactly at a start is stated as the only point that can match two segments.

Each sentence was checked against the population it names (the table below).

## What was checked, with results

All SQL ran on the local fwapg on 2026-12-02.

- **The code.** The LATERAL and link's `lnk_aggregate()` (link `origin/main` f0b02ad7, `R/lnk_aggregate.R:191-203`) match: same table, the same `>=` / `<` range, `ORDER BY s.downstream_route_measure DESC, s.linear_feature_id` and `LIMIT 1`. frs_aggregate() reads link's own `pg_temp.lnk_agg_pts`, so the blue line key and measure are the same values on both sides. `ref` is `s.*`, so `ref.linear_feature_id`, `ref.wscode_ltree` and `ref.localcode_ltree` are still there, and link's `where` names the row fresh now picks. In ADMS no segment start lies in three segments (0), and the order ends on the unique `linear_feature_id`.
- **The tests.** `test-frs_aggregate.R` ran with `NOT_CRAN=true` against the local fwapg: 41 expectations, 0 failed, 0 errors, 0 skipped.
- **The fixture.** The fixture's figures were re-derived with the old SQL: upstream 4 and 787.6 m, downstream 974 and 400,716.1 m.
- **The ADMS old-against-new comparison.** Re-derived from scratch: 4,398,030 against 2,924,693 joined rows, 3,522 changed counts of which 1,756 are exactly double, 9 lost rows (7 of edge type 1100, 2 of 1350, all with a NULL local code), 0 gained, and 10,245 old rows on the lost points.
- **Overlap sizes.** Province-wide, from each segment against the one before it on its blue line: 1,563,719 overlaps in 246 groups, 68,524 at 1 mm or more, 0 at 1 cm, the largest 9.267 mm. ADMS + BULK, binned: 17, 27, 13,313 and 766, the largest 4.107 mm.
- **Lint.** Run in a detached `origin/main` worktree, since removed: the test file has 3 lints on main and 8 on the branch, all indentation. `R/frs_aggregate.R` has 0 on both.

## Findings

- **[severity: fragile]** planning/active/task_plan.md:34: "The candidate set is the same as before, so no point that used to match is lost; the change only picks one row."
  - This contradicts the branch's own measurement at findings.md:87. Re-derived here: 9 ADMS segment starts returned a row on main and return none on the branch.
  - The candidate set is unchanged, but the row the LATERAL picks can sit on a segment with a NULL local code, and that segment's upstream walk finds nothing.
  - The archive README is built from this file, so the false sentence would become the record of what the fix does.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** Two sentences say the old join counted *every* feature twice:
  - R/frs_aggregate.R:174 (a shipped code comment): "a point there would match two and join every feature twice".
  - planning/active/task_plan.md:8: "Every upstream feature then joins twice, and every metric doubles."
  - That is true only when the two segments share their codes. In ADMS, 3,693 segment starts lie in two segments, and 1,775 of those pairs have different codes. Of the 3,522 counts the fix changed, only 1,756 were exact doubles; the rest were the sum of two different walks.
  - In the 171 pairs where the upper segment has a NULL local code, the old result was the lower segment's walk alone, with no feature joined twice.
  - Non-additive metrics (`MAX`, `COUNT(DISTINCT …)`) do not double either.
  - findings.md:18 says the same, but it is copied from the issue body, which is accepted as the issue's own claim.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** Three places say "`fwa_downstream()` leaves out the point's own stream": tests/testthat/test-frs_aggregate.R:217, planning/active/findings.md:51 and planning/active/findings.md:58.
  - That holds only on the fixture's line, where both segments have `wscode_ltree = localcode_ltree`. There the first arm compares equal codes, and the second arm excludes a feature with the point's own wscode.
  - On a stream with tributaries, the first arm (`subltree(localcode_a, 0, nlevel(localcode_b)) > localcode_b`, with `wscode_a <@ wscode_b`) does include the stream's own segments below the point. Only its bottom stretch, where `wscode = localcode`, is left out.
  - Measured: of the first 200 ADMS segments with `wscode != localcode`, 160 have own-stream segments that `fwa_downstream()` returns, 32,929 rows in all.
  - The fixture's design is right (it needs the ancestor segments). The sentence states the fixture's behaviour as the function's.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** R/frs_aggregate.R:40-42 (and man/frs_aggregate.Rd:70-72): "A point whose measure no segment's range holds returns no row: one past the top of its blue line, or in one of the gaps FWA leaves between some consecutive segments."
  - The colon reads as the full list, and it is not.
  - Province-wide, 1,099 blue lines have no segment starting at measure 0 (their lowest start is above 1 m on every one, and above 100 m on 1,030). A point below a line's first segment matches nothing.
  - A point exactly at a line's top `upstream_route_measure` is not past the top, and it matches nothing too, because the range is half-open.
  - So does a point whose blue line key FWA does not have.
  - Fix: state the set by its definition, as the sentence already starts to ("whose measure no segment's range holds"), and either drop the list or mark it as examples.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** Two planning sentences make "at a segment's start" the only case that matches two segments:
  - planning/active/findings.md:44: "A point placed exactly at a segment's start is the one that matches two segments."
  - planning/active/task_plan.md:11: "Points placed at a segment's start … are the ones that hit it."
  - Any point in `[a.downstream_route_measure, b.upstream_route_measure)` matches two segments, a window of up to 9.27 mm. The help page's own wording, "at or just above the start", is the correct one.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

No bug was found in the SQL change or the tests, and no private fact was found in the diff.

## Every claim the branch wrote, with a verdict

| # | Where | Claim | Verdict |
|---|---|---|---|
| 1 | R/frs_aggregate.R:23-26 (`.Rd` same) | `where` sees `p` and `ref`, and `ref` is every column of `fwa_stream_networks_sp` | Verified: the LATERAL selects `s.*`, and `where` is pasted into the feature join's ON clause |
| 2 | R:33-34 | each point is placed on one segment, the one whose `[ds, us)` holds its measure | Verified: same range predicate, `LIMIT 1` |
| 3 | R:35 | overlaps reach up to about a centimetre | Verified: province max 9.267 mm, 0 at 1 cm |
| 4 | R:36-37 | a point at or just above a start can also lie in the segment below | Verified: the window is `[a.ds, b.us)` |
| 5 | R:37-39 | takes the highest ds, then the lowest id, the same rule `frs_point_snap()` uses for a tie | Verified: `frs_point_snap.R:464` orders `<measure> DESC, <lfid>` |
| 6 | R:39-40 | each feature is then counted once per point | Verified: one `ref` row per point; 0 ADMS starts in three segments |
| 7 | R:40-42 | no-row cases: past the top, or in a gap | **Wrong (incomplete)**: also below the bottom (1,099 blue lines), exactly at the top, an unknown blk. Finding 4 |
| 8 | R:172-174 comment | a point at an overlap "would match two and join every feature twice" | **Wrong**: 1,775 of 3,693 ADMS pairs differ in codes. Finding 2 |
| 9 | R:175 comment | highest start, then lowest id is `frs_point_snap()`'s and fwapg's rule | Verified for frs_point_snap (as 5); fwapg's taken from the repo's CLAUDE.md (fwapg#41) |
| 10 | test:41 comment | joins the base table, one segment per point, as `ref` | Verified |
| 11 | test:128-129, 133, 137 comments | the tie-break; the range match is the old one; every column is reachable | Verified against the SQL |
| 12 | test:196-197 comment | a point at a's start lies in both ranges | Verified: `n_hold == 2` passes; fixture 0.71 mm overlap |
| 13 | test:215-217 comment | `fwa_downstream()` leaves out the point's own stream | **Wrong in general**, true of the fixture line. Finding 3 |
| 14 | test:234, 246, 268-269 comments | the fixture has two holding segments; each feature once from a; link's form agrees | Verified: the test passes, 41 expectations |
| 15 | task_plan:3, findings:3-31 | issue text (header, What happens, link workaround, options) | Copied from the issue body; accepted |
| 16 | task_plan:8 | `R/frs_aggregate.R:158-180` holds the old join | Verified at `origin/main` |
| 17 | task_plan:8 | every upstream feature joins twice, every metric doubles | **Wrong**. Finding 2 |
| 18 | task_plan:11 | every overlap is float noise under 1 cm; ADMS+BULK 14,123 = 13,313 + 766 + 44; province 1,563,719 / 246 / 68,524 / 9.27 mm | Verified |
| 19 | task_plan:11 | points at a segment's start are the ones that hit it | **Imprecise**: any point in the overlap window. Finding 5 |
| 20 | task_plan:12 | link resolves with `LEFT JOIN LATERAL … LIMIT 1` at ~185-245, and passes `ref.linear_feature_id = p.ref_lfid` | Verified: `R/lnk_aggregate.R:191-203`, `:213`, call at `:242` |
| 21 | task_plan:12 | the same rule as frs_point_snap's and fwapg's, so link's output does not change | Verified for the SQL; same points table |
| 22 | task_plan:13 | `where` goes into the ON clause; link names `ref.linear_feature_id`, `ref.wscode_ltree`, `ref.localcode_ltree` | Verified |
| 23 | task_plan:14 | the `(blue_line_key, downstream_route_measure)` btree exists | Verified: `fwa_streamnetworks_blkey_measure_idx` |
| 24 | task_plan:15 | in fresh only `data-raw/vignette_habitat_pipeline.R` calls `frs_aggregate()`, at bcfishpass crossings | Verified for the callers (grep of R/, data-raw/, vignettes/); the call also has one outlet point, which line 40 names |
| 25 | task_plan:34 | same candidate set, so no point that used to match is lost | **Wrong**: 9 ADMS points lose their row. Finding 1 |
| 26 | task_plan:43 | this repo has no development heading in NEWS | Verified: NEWS.md opens `# fresh 0.57.1` |
| 27 | findings:40-43 | ADMS+BULK bins 17 / 27 / 13,313 / 766 (to 4.1e-3) | Verified (largest 4.107 mm) |
| 28 | findings:44 | under 4.2 mm in these two groups; the province-wide figures | Verified |
| 29 | findings:44 | a point exactly at a start is the one that matches two | **Imprecise**. Finding 5 |
| 30 | findings:45 | group totals ADMS 3,693, BABL 8,974, BULK 10,430, LKEL 738, MORR 8,354 | Verified |
| 31 | findings:51, 58 | `fwa_downstream()` leaves out the point's own stream | **Wrong in general**. Finding 3 |
| 32 | findings:55 | fixture: blk 356172286, 700243221 starts at 343.867921, 700243248 ends at 343.868631, 0.7 mm | Verified (0.710 mm) |
| 33 | findings:56-57 | main: up 4 / 787.6 m vs 2 / 393.8 m; down 974 / 400,716.1 m vs 487 / 200,358.1 m | Verified with the old SQL |
| 34 | findings:58 | every segment on this line has the same wscode and localcode | Verified: two segments, `wscode = localcode` on both |
| 35 | findings:59 | link's `where` form already passes on main | Verified by construction (the `where` picks a's row from the two) |
| 36 | findings:63 | link f0b02ad7, fresh main 749e141, branch ad9a009, about 16 min a side | SHAs verified (749e141 is the merge-base and `origin/main`); timing not re-run |
| 37 | findings:64 | 1,676 tests, 7,367 passes, 0 failed, 0 errors, 11 skipped, identical per test | Not re-run (about 32 min); taken from the record |
| 38 | findings:65 | link's overlap test passes on both, and link's output cannot change | Code verified as in 20-21; the pass is from the record |
| 39 | findings:66 | `data-raw/pretest_run.sh` exists in link | Verified on link `origin/main` |
| 40 | findings:67 | filed link#564 | Verified: open, titled for dropping the restriction |
| 41 | findings:71 | the six cached `$agg` points each lie in exactly one segment | Verified (count 1 for each, at full precision) |
| 42 | findings:75 | 11,520 ADMS segments; features in a temp table with GiST and btree | Count verified; indexes not checked (scratch script) |
| 43 | findings:77-80, 82 | 6.86 / 6.55 s against 4.04 / 4.00 s; about 40% faster | Timings not re-run; the arithmetic is right (6.71 to 4.02 s, 40%) |
| 44 | findings:85 | 3,522 changed, 1,756 exact doubles; the rest have differing codes and summed both walks | Verified (a non-double needs differing codes) |
| 45 | findings:86 | 1,463,092 of 4,398,030 (33%) extra | Verified: 4,398,030 − 2,924,693 − 10,245 |
| 46 | findings:87 | 9 lose a row, NULL local code, 7 × 1100 and 2 × 1350; upstream finds nothing; downstream can, through the arm that does not read the local code; link resolves them the same way | Verified (re-derived; the function definitions read) |
| 47 | findings:88 | every segment start resolves to its own segment, 0 exceptions | Verified (0 of 11,520) |
| 48 | findings:90 | doubling is far more common than the issue's crossing counts suggest | Judgement, consistent with 1,756 doubles among 11,520 starts |
| 49 | progress:10 | Phase 1: unit and live tests; fails on main with every sum doubled; commit 5900a0a | Verified: the fixture's sums are exact doubles; commit exists |
| 50 | progress:15-17 | Phase 2: the LATERAL text; `@details`; `where` names `p` and `ref`; 41 expectations pass; the assertion correction | Verified |
| 51 | progress:20 | Phase 3: link identical; vignette points in one segment; 6.7 to 4.0 s; 3,522 corrected; 9 return no upstream row; link#564 | Verified except link's suite and the timings (as 37, 43) |
| 52 | progress:22 | lint: R file adds none; test file adds 5, beside its 3 | Verified (3 to 8) |

index, diff and changed files read from file
