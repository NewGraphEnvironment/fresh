# Code-check round 4 (terminal enumeration), #333

Reviewer: enumeration by construction over every added line of the branch diff
(`git diff origin/main...HEAD`, origin/main = 749e141) in R/frs_aggregate.R, man/frs_aggregate.Rd,
tests/testthat/test-frs_aggregate.R, planning/active/{task_plan,findings,progress}.md. Issue-body
text quoted verbatim is skipped (task_plan.md line 3; findings.md "Issue context", "What happens",
"How link works around it", "Options", which are the issue body word for word, checked with
`gh issue view 333`).

## Checklist read

- code-check-infra.md: in full.
- code-check-r.md: by heading, 13 read ("`on.exit()` at a script's top level never fires", "Tests that
  silently do not run", "testthat counts an uncaught error under `error`, not `failed`", "A
  `skip_if_not()` skips only its own `test_that()` block", "`expect_gt()` and friends take no `info`
  argument", "A database driver's value is not a base R type — and it fails twice", "A value compared
  as `::text` in SQL has PostgreSQL's spelling, not R's", "Under `R CMD check`, tests run from a temp dir
  against the INSTALLED package", "`tolerance` in testthat is RELATIVE, so it pins a published figure far
  more loosely than it looks", "Postgres row order is never fixed unless the query fixes it, so a pick, a
  float sum and a presence check can each depend on it", "`sprintf(\"%g\", x)` writes `Inf` and `NA` into
  SQL as bare words, which Postgres reads as column names", "Verify a float-formatting fix in its
  consumer, not through `as.numeric()`", "An `information_schema` lookup by the literal table name misses
  what Postgres resolves" (index line only)); 123 not read.
- code-check-shell.md: by heading, 1 read ("`git diff a..b` compares TIPS; a change on `a` shows up as
  the branch's"); 75 not read.
- code-check-spatial.md: by heading, 4 read ("FWA `upstream_route_measure` misses the next segment's
  start", "FWA main flow is not edge type 1000 alone", "FWA lookup area follows watershed codes, so side
  channels get the river's", "A relation between FWA watershed codes is not a place"); 96 not read.
- code-check.md: prose of all 14 H3s under `## Mechanisms` (table rows skipped); no other H3 read.

## Findings

No code defect. The LATERAL, link compatibility and the tests' power all hold (see "Code" below).
Eight prose claims are wrong against their source of truth, all in planning files:

1. **[fragile]** planning/active/findings.md:85, :86, :90: the numerators and denominators come from
   different populations. "3,522 of 11,520 segment starts had a different count" and "1,463,092 of the
   old query's 4,398,030 joined rows (33%) were extra" count only the 11,511 starts that return a row
   both ways, but divide by all 11,520. Re-derived on the local fwapg with the same setup: 3,531 of the
   11,520 changed result, and 1,473,337 of the old 4,398,030 rows (33.5%) are missing from the new
   result. The difference is the 9 lost points, which had 10,245 old rows. Line 90 repeats "3,522 of
   ADMS's 11,520". Fix: write "of the 11,511 that return a row both ways", or count the 9 in (3,531;
   1,473,337, 33.5%). progress.md:21 ("3,522 counts corrected and 9 points ... now returning no upstream
   row") gives the two as disjoint sets, so it is right.
   - **Rule:** code-check.md "One fact derived twice"

2. **[fragile]** planning/active/task_plan.md:11 ("Every overlap is float noise, under 1 cm"),
   findings.md:44 ("every overlap is float noise under 4.2 mm") and findings.md:87 ("float overlap"):
   the cause these name was never measured, and it is wrong. `upstream_route_measure` is a generated
   column, `downstream_route_measure + st_length(geom)` (information_schema.columns). Over all 1,563,633
   overlapping boundaries with a previous upstream measure above 1 m, `downstream_route_measure +
   length_metre` of the segment below meets the next start within 1 µm at 1,561,565 of them. The overlap
   is therefore geometry length against FWA's length attribute, not floating-point rounding. It is also
   far above double-precision rounding (about 1e-10 m at these measures), and it is more than one float32
   ulp at 1,027,819 boundaries (up to 8,262 ulps). The sizes are right. Only the word "float" is wrong.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a justification never
     measured)

3. **[fragile]** planning/active/task_plan.md:11: "(break positions and crossings snapped to a vertex sit
   at the start)" is wrong for crossings. frs_point_snap()'s measure is `CEIL(GREATEST(ds, FLOOR(LEAST(us,
   m))))`, the bcfishpass rule (R/frs_point_snap.R:451-454). A point at a vertex lands on the start
   rounded up to the next whole metre, not on the start itself. Measured: a point at 700243221's start
   vertex (the fixture) snaps to 700243221 at measure 344. That is above 700243248's upstream end
   (343.8686), so it lies in one segment only. A crossing placed this way lands in the overlap window
   only when the start sits within the overlap below a whole metre, which fits the issue's 2 of 9,192
   crossings. Break positions were not measured.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a claim of set membership
     not executed)

4. **[fragile]** planning/active/findings.md:58: "(on a stream with tributaries it would find those below
   the point)" over-claims. `fwa_downstream()`'s 4-argument arm needs `subltree(local_a) > local_b`, so a
   same-line segment that shares the point's local code is not found. Neither is the bottom segment,
   whose local code equals the wscode. Measured over ADMS points on segments with wscode != localcode:
   184,520 of 197,194 same-line segments below are found. Of the 12,674 missed, 3,451 share the point's
   local code and 9,171 are bottom segments. Fix: "would find those below it whose local code is lower".
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (universal quantifier)

5. **[fragile]** planning/active/progress.md:11: "It fails on main with every sum doubled." I ran the
   branch's test file against origin/main's R/frs_aggregate.R in a worktree. The upstream and downstream
   halves fail doubled (4 vs 2 and 787.6 vs 393.8; 974 vs 487 and 400,716.1 vs 200,358.1). The link-form
   assertions (`got_ref`) pass on main, which findings.md:59 itself says. So 4 of the test's 6 sums
   double, not every sum. Fix: "with the upstream and downstream sums doubled".
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (universal quantifier)

6. **[fragile]** planning/active/task_plan.md:8: "so every metric sums both segments' walks: exactly
   double where the two share their codes". `metrics` takes any SQL aggregate. Only an additive one
   (`SUM`, `COUNT(*)`) sums both walks and doubles. `MAX`, `bool_or` or `COUNT(DISTINCT ...)` over the
   two walks gives the same result as over one walk where the codes match. Fix: "every additive metric
   (SUM, COUNT)". The roxygen does not make this claim.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (universal quantifier)

7. **[fragile]** planning/active/task_plan.md:24 (ticked): "The existing assertions
   (`fwa_stream_networks_sp ref`, `ref.wscode_ltree`, GROUP BY) keep passing." The
   `fwa_stream_networks_sp ref` assertion did not keep passing. It was replaced
   (test-frs_aggregate.R:41-43, recorded as a plan correction in progress.md:17). The ticked box still
   says it held. Fix: correct the label in place, as round 3 did for the Phase 2 item.
   - **Rule:** none

8. **[fragile]** planning/active/progress.md:23: "The test file adds 5 indentation lints on multi-line SQL
   strings". The count is right: lintr gives 3 on main and 8 on the branch, at lines 132, 220, 231, 234
   and 250. Only 3 of the 5 are on SQL strings (220, 231, 250). Line 234 is the `sprintf()` arguments
   after one, and line 132 is the second argument of the unit test's `expect_match()`, a one-line regexp.
   "in the style of the 3 it already has" does not hold either: of the existing 3, lines 176 and 180 are
   arguments to an `frs_aggregate()` call.
   - **Rule:** none

## Code (beyond the enumeration)

- **LATERAL:** `CROSS JOIN LATERAL (SELECT s.* ... ORDER BY s.downstream_route_measure DESC,
  s.linear_feature_id LIMIT 1) ref`. The order ends on a unique key (linear_feature_id), so the pick is
  deterministic. A point that no segment holds is dropped, as with the old inner join. `where` is still
  pasted into the feature join's ON clause, where `p`, `ref` and `f` are all in scope. The EXPLAIN shows
  a backward index scan on `fwa_streamnetworks_blkey_measure_idx`.
- **Province-wide, every overlapping start lies in exactly one other segment, the one immediately
  before it:** 1,563,719 pairs, max one other holder, and the lag-based count is equal. So "match two"
  and "the segment below it" hold for every point, not only segment starts.
- **link (origin/main f0b02ad7, R/lnk_aggregate.R:191-203, 212-216, 242-251):** its LATERAL has the same
  candidate predicate (`s.blue_line_key = u.blue_line_key`, `>= ds`, `< us`) and the same order. So
  fresh's single `ref` row is always the row `p.ref_lfid` names, and `ref.wscode_ltree` /
  `ref.localcode_ltree` stay available through `s.*`. link's output cannot change. The NULL-ref_lfid
  case had no `ref` rows before either.
- **Test power:** with origin/main's R/frs_aggregate.R and the branch tests, 7 assertions fail: 3
  unit-test regexps and 4 live sums. With `DESC` mutated to `ASC`, 1 unit assertion and 2 live
  assertions (the link form) fail, so the tie-break is pinned live as well as by regexp. The branch run
  gives 41 expectations, 0 failed, 0 error, 0 skipped. test-test_table_names.R passes (30).
- `format(o$lfid_at, scientific = FALSE)` handles a bigint arriving as `integer64` (format.integer64
  goes through as.character) as well as a double. The blue line key goes through `as.integer()` and the
  measure through `.frs_sql_exact()`, as the repo convention asks.

## Enumeration

Verdicts: VERIFIED, WRONG (a finding above), TAKEN (a number taken from findings.md as the brief
allows: link's suite and the timings), UNCHECKABLE (session history no artifact records), n/a
(instruction or checkbox label with no claim). SQL ran on the local fwapg, 2026-12-02 16:2x UTC, idle
server (`pg_stat_activity` showed 0 other active queries).

### R/frs_aggregate.R roxygen, man/frs_aggregate.Rd, code comments

| # | Sentence | Verdict | How |
|---|---|---|---|
| R1 | `where`: the point is `p`, its segment is `ref` (every column of fwa_stream_networks_sp), so a predicate can compare a feature with the point's position | VERIFIED | code: `SELECT s.*`, where in the ON clause after the LATERAL. link's form runs in the live test |
| R2 | Each point is placed on one segment of its blue line, the one whose `[ds, us)` holds its measure | VERIFIED | code |
| R3 | Segments can overlap by up to about a centimetre, so a point at or just above a start can also lie in the segment below | VERIFIED | window SQL: max 9.27 mm, 0 at or above 1 cm. Every overlapped segment is the immediate predecessor |
| R4 | Such a point takes highest ds, then lowest lfid, the same rule frs_point_snap() uses for a tie | VERIFIED | R/frs_point_snap.R:464, :481 (`measure_raw` = `s.downstream_route_measure`) |
| R5 | Each feature on the network is then counted once per point | VERIFIED | `LIMIT 1` gives at most 1 `ref` row, so at most 1 joined row per feature row. Live test |
| R6 | A point whose measure no segment's range holds returns no row | VERIFIED | CROSS JOIN LATERAL with an empty subquery drops `p` |
| Rd1-6 | The same six sentences in man/frs_aggregate.Rd | VERIFIED | diff: generated and identical |
| C1 | Resolve network position ... to ONE segment per point | VERIFIED | code |
| C2 | FWA segments can overlap (the next starts before the last ends) | VERIFIED | lag SQL: all 1,563,719 overlaps are with the previous segment |
| C3 | A point there would match two and join each feature once per segment | VERIFIED | max holders 2 province-wide. Old join read in git |
| C4 | Highest start, then lowest id: frs_point_snap()'s and fwapg's rule | VERIFIED | point_snap code. fwapg origin/main `db/migrations/202610240132__indexpoint_tiebreak.sql`:80-84 |

### tests/testthat/test-frs_aggregate.R

| # | Sentence / intent | Verdict | How |
|---|---|---|---|
| T1 | Joins to FWA base table for ltree codes, one segment per point as `ref` | VERIFIED | code |
| T2 | One row per point: highest start, then lowest id (point_snap's and fwapg's tie-break) | VERIFIED | as C4 |
| T3 | The range match is the one the old join used, on the lateral's rows | VERIFIED | `git diff`: same three predicates |
| T4 | Every column of the segment stays reachable as `ref.<col>` from `where` | VERIFIED | `SELECT s.*` |
| T5 | A blue line where a (a) starts before b below ends: a point at a's start lies in both ranges | VERIFIED | fixture SQL picks 356172286 / 700243221 / 700243248; `n_hold == 2` passes |
| T6 | Features: the point's line for upstream, and the group's ancestor-wscode segments for downstream | VERIFIED | SQL text; `w$n > 0` both directions |
| T7 | On this line every segment's wscode equals its localcode, so fwa_downstream() finds none of the line's segments | VERIFIED | 2 of 2 equal; 0 rows; function source |
| T8 | The fixture really has two segments holding the point | VERIFIED | test run |
| T9 | Each distinct feature once, walked from the point's own segment (a) | VERIFIED | `want()` joins `r.linear_feature_id = lfid_at` |
| T10 | link's form: `where` names the segment through `ref`, still the whole row, and agrees | VERIFIED | passes; the ASC mutation fails it |
| T11 | Assertions can fail on the old code | VERIFIED | worktree with main's file: 7 failures (3 regexp, 4 doubled sums) |

### planning/active/task_plan.md

| # | Sentence | Verdict | How |
|---|---|---|---|
| P1 | frs_aggregate() (`R/frs_aggregate.R:158-180`) finds the segment with a plain range join | VERIFIED | origin/main file lines 158-180 |
| P2 | Where a segment starts before the previous ends, a point at or above that start matches two `ref` rows | VERIFIED | max holders SQL |
| P3 | Each feature joins once per segment, so every metric sums both walks: exactly double where codes match | WRONG | finding 6 |
| P4 | Every overlap is float noise, under 1 cm | WRONG | finding 2 (the size is verified) |
| P5 | ADMS+BULK 14,123 pairs: 13,313 at 1 µm-1 mm, 766 at 1-4.1 mm, 44 below 1 µm | VERIFIED | bucket SQL (max 4.107 mm) |
| P6 | Province 1,563,719 pairs, 246 groups, 68,524 at ≥1 mm, largest 9.27 mm | VERIFIED | window SQL |
| P7 | A point from a start to the end of the segment below (break positions and crossings snapped to a vertex sit at the start) hits it | WRONG | finding 3 (the window is verified; the parenthetical is not) |
| P8 | link works around it: LEFT JOIN LATERAL ... LIMIT 1, then `where = ref.linear_feature_id = p.ref_lfid AND ...` | VERIFIED | link origin/main lnk_aggregate.R:191-216 |
| P9 | That rule is frs_point_snap()'s and fwapg's | VERIFIED | as C4 |
| P10 | With the same rule fresh picks the row link names, so link's output does not change | VERIFIED | identical predicate and order (code) |
| P11 | `where` is pasted into the ON clause, so it can name `ref` columns | VERIFIED | code |
| P12 | link names ref.linear_feature_id, ref.wscode_ltree, ref.localcode_ltree | VERIFIED | lnk_aggregate.R:212-216 |
| P13 | The (blk, ds) btree exists, so the LATERAL is an index probe | VERIFIED | pg_indexes; EXPLAIN |
| P14 | In fresh only data-raw/vignette_habitat_pipeline.R calls frs_aggregate(), at bcfishpass crossings, cached | VERIFIED | git grep (also the subbasin outlet point, which Phase 3 names) |
| P15 | Option 1 decided in the plan and approved by the owner at the gate | UNCHECKABLE | session history |
| P16 | It fixes every caller, and link can later drop its workaround | VERIFIED | code; link#564 |
| P17 | Option 2 would leave every other caller silently wrong | VERIFIED | an unrestricted `ref` doubles additive metrics at overlaps |
| P18 | The LATERAL selects `s.*`, so any `ref.<col>` keeps working | VERIFIED | code |
| P19 | Tie-break is the one frs_point_snap(), fwapg and link use | VERIFIED | as C4, P8 |
| P20 | Phase 1 box: existing assertions (`fwa_stream_networks_sp ref`, ...) keep passing | WRONG | finding 7 |
| P21a-e | Live-test plan: find a pair (not 999, localcode not NULL), skip_if none; pg_temp tables keep the namespace guard satisfied; COUNT/SUM equal distinct `fwa_upstream` features; repeat downstream; repeat link's form | VERIFIED (5) | test code; test-test_table_names.R passes |
| P22 | The new tests fail on the current code (doubled sums) before the fix | VERIFIED | worktree run |
| P23a | Phase 2 fix text (CROSS JOIN LATERAL ... LIMIT 1) | VERIFIED | code |
| P23b | Same candidate set, so every point that matched still matches one; the change only picks a row | VERIFIED | code |
| P23c | Correction: a point whose picked segment has a NULL local code can lose its borrowed row, 9 of ADMS's starts | VERIFIED | ADMS SQL: 9 |
| P24 | Roxygen box label | n/a | |
| P25a-c | Phase 3 labels: link suite, vignette, cost | n/a (3) | |
| P25d | File a link issue | VERIFIED | link#564 open, title matches |
| P25e | NEWS: no development heading, bullet goes in PR body | VERIFIED | NEWS.md top is `# fresh 0.57.1` = DESCRIPTION |
| P26a-g | Phase 4 and Validation boxes | n/a (7) | |
| P27a | The live test fails on main with doubled sums and passes on the branch | VERIFIED | both runs |
| P27b | link's suite results are identical | TAKEN | findings.md |
| P27c | The vignette's cached points are checked | VERIFIED | SQL, 6 points with 1 holder each |
| P27d | Query cost measured before and after | TAKEN | findings.md |

### planning/active/findings.md

| # | Sentence | Verdict | How |
|---|---|---|---|
| F1 | Overlap-magnitude table (17 / 27 / 13,313 / 766) | VERIFIED | bucket SQL |
| F2 | Predicate: a's start inside b's `[ds, us)` on one blue line | VERIFIED | SQL |
| F3 | In these two groups every overlap is float noise under 4.2 mm | WRONG | finding 2 (size verified) |
| F4 | Province 1,563,719 pairs, 246 groups, 68,524 at ≥1 mm, largest 9.27 mm, none at 1 cm | VERIFIED | window SQL |
| F5 | A point from a start to the end of the segment below matches both | VERIFIED | max holders SQL |
| F6 | Group totals ADMS 3,693, BABL 8,974, BULK 10,430, LKEL 738, MORR 8,354 | VERIFIED | SQL |
| F7 | Errors row: downstream found 0, because wscode = localcode on the line | VERIFIED | SQL |
| F8 | Fixture 356172286; 700243221 starts 343.867921, 700243248 ends 343.868631; 0.7 mm | VERIFIED | SQL (0.710 mm) |
| F9 | A point at 700243221's start sits in both | VERIFIED | n_hold |
| F10 | Upstream on main 4 / 787.6 m against 2 / 393.8 m | VERIFIED | worktree run |
| F11 | Downstream on main 974 / 400,716.1 against 487 / 200,358.1 | VERIFIED | worktree run |
| F12 | wscode = localcode so none found (on a stream with tributaries it would find those below) | WRONG | finding 4 (first clause verified) |
| F13 | So the downstream half needs the ancestor-wscode segments | VERIFIED | T6/T7 |
| F14 | link's form already passes on main; that restriction is link's workaround | VERIFIED | worktree run |
| F15 | link f0b02ad7 run against fresh 749e141 and ad9a009, test_local, ~16 min | TAKEN | SHAs verified (ad9a009 is on the branch, 749e141 = origin/main) |
| F16 | 1,676 tests, 7,367 passes, 0/0, 11 skipped; identical per test | TAKEN | |
| F17 | The #478 overlap test passes on both | TAKEN | test exists at link test-lnk_aggregate.R:165 |
| F18 | link names the segment through `where` with the same rule, so its output cannot change | VERIFIED | code (identical predicate and order) |
| F19 | A full link pipeline was not run; link's data-raw/pretest_run.sh is the gate | VERIFIED | file on link origin/main |
| F20 | Filed link#564 | VERIFIED | gh |
| F21 | All six cached points (five crossings and the subbasin total) lie in exactly one segment | VERIFIED | SQL on rds values at %.17g |
| F22 | The cached numbers stand | VERIFIED | follows from F21 |
| F23 | The measurement was a psql script in the scratchpad | UNCHECKABLE | not committed |
| F24 | Points: the start of each of ADMS's 11,520 segments | VERIFIED | count |
| F25 | Features: the same 11,520 in a temp table with GiST/btree; COUNT(*) upstream; A B B A | VERIFIED | same setup reproduces 4,398,030 / 3,522 / 1,756 / 9 |
| F26 | Timing table | TAKEN | |
| F27 | About 40% faster | VERIFIED | 6.705 s to 4.02 s = 40.0% |
| F28 | 3,522 of 11,520 starts had a different count | WRONG | finding 1 |
| F29 | In 1,756 the old count was exactly double | VERIFIED | SQL |
| F30 | In the rest the codes differ and the old count summed both walks | VERIFIED | 1,766 rows, 0 with matching codes |
| F31 | 1,463,092 of 4,398,030 joined rows (33%) were extra | WRONG | finding 1 |
| F32 | 9 points returned a row before and none now | VERIFIED | SQL |
| F33 | Each at a NULL-localcode start (1100 ×7, 1350 ×2); float overlap put it in the mapped segment below | WRONG | finding 2 ("float"); the rest verified |
| F34 | Now resolves to its own segment, whose upstream walk finds nothing with a NULL local code | VERIFIED | fwa_upstream source: every arm reads localcode_a |
| F35 | A downstream walk from such a segment can still find rows | VERIFIED | 5 of the 9 find rows; arm 2 does not read localcode_a |
| F36 | link resolves these the same way | VERIFIED | same LATERAL |
| F37 | Every segment start resolves to its own segment (0 exceptions) | VERIFIED | SQL: 0 exceptions, 0 unresolved |
| F38 | Miscount common among starts (3,522 of ADMS's 11,520) | WRONG | finding 1 |
| F39 | The issue's counts are of crossings, a different population | VERIFIED | issue body |

### planning/active/progress.md

| # | Sentence | Verdict | How |
|---|---|---|---|
| G1 | Plan-mode exploration, phases approved by user | UNCHECKABLE | session history |
| G2 | Branch created off origin/main | VERIFIED | merge-base = 749e141 = origin/main |
| G3a-b | Scaffolded baseline; Next | n/a (2) | |
| G4 | Phase 1: unit test and live overlap test (up, down, link form) | VERIFIED | diff |
| G5 | It fails on main with every sum doubled | WRONG | finding 5 |
| G6 | Commits: 5900a0a | VERIFIED | on branch |
| G7a | Next: the fix | n/a | |
| G7 | Phase 2: LATERAL ... LIMIT 1 | VERIFIED | code |
| G8 | Roxygen gains @details; `where` names `p` and `ref` | VERIFIED | diff |
| G9 | The test file's 41 expectations pass | VERIFIED | run: nb sum 41, 0 failed/error/skip |
| G10 | Plan correction: the `fwa_stream_networks_sp ref` assertion now matches both parts | VERIFIED | diff |
| G10a | Next | n/a | |
| G11 | link suite identical (1,676 / 7,367 / 0) | TAKEN | |
| G12 | Vignette points each sit in one segment | VERIFIED | SQL |
| G13 | Cost 6.7 s to 4.0 s; 3,522 corrected and 9 lost | VERIFIED | timings taken; counts disjoint and reproduced |
| G14 | Filed link#564 | VERIFIED | gh |
| G15 | NEWS has no development heading | VERIFIED | NEWS.md |
| G16 | Lint: R/frs_aggregate.R adds none | VERIFIED | lintr 0 / 0 |
| G17 | Test file adds 5 indentation lints on multi-line SQL strings, in the style of the 3 | WRONG | finding 8 (the count is verified) |
| G18 | Next | n/a | |

### Counts

Total sentences: 134 (code and docs 27, task_plan 46, findings 39, progress 22).
VERIFIED 96 · WRONG 12 (P3, P4, P7, P20, F3, F12, F28, F31, F33, F38, G5, G17; these are eight
findings) · TAKEN 7 · UNCHECKABLE 3 · n/a 16.

index, diff and changed files read from file
