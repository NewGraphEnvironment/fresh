# Code-check round 5 (terminal enumeration), #333

Scope: the 12 sentences round 4 found WRONG, as they stand after 5ca6a01, every sentence on a line
that commit added or rewrote, and every other added sentence on the branch (`git diff
origin/main...HEAD`, origin/main = 749e141) that states one of the same facts. Issue-body text
(task_plan.md line 3; findings.md lines 3-31) and review-round*.md are skipped.

## Checklist read

- code-check.md: the prose of "A guard's scope, escape hatches, and remedies" and "One fact derived
  twice" (instance table of the latter skimmed), read from the full-text file.
- planning/active/review-round4.md in full (its table and SQL results).
- The fix diff (5ca6a01) and the full branch diff; R/frs_aggregate.R lines 132-200;
  tests/testthat/test-frs_aggregate.R added lines; current task_plan.md, findings.md, progress.md.

index, diff and changed files read from file

## Re-derived this round (local fwapg, idle: 0 other active queries)

- ADMS segment starts, same setup as findings.md "Cost and effect" (11,520 points, 11,520 features,
  `COUNT(*)` upstream): old join 4,398,030 rows, new 2,924,693; points with a row: old 10,467, new
  10,458; 9 lost a row, 3,522 changed count, 1,756 exact doubles, 0 points with a new row and no old
  row. 4,398,030 - 2,924,693 = 1,473,337 = 33.50%.
- ADMS + BULK overlap pairs: 14,123; 766 at >= 1 mm; 44 below 1 um; max 4.1068 mm (one pair above
  4.1 mm, which rounds to the 4.1 written).
- lintr on the test file (repo .lintr): main 3, branch 8, all `indentation_linter`.
- Unmapped segments overlapped at their top: 73 province-wide (0 in ADMS) where a segment with a
  non-NULL `localcode_ltree` starts inside the range of a segment whose `localcode_ltree` is NULL.

## Findings

1. **[fragile]** planning/active/findings.md:87: "It now resolves to its own segment, whose upstream
   walk finds nothing with a NULL local code, as it already did for any other point on such a
   segment." The last clause is a universal over points on unmapped segments that was never counted.
   73 unmapped segments province-wide have a mapped segment starting inside their range (0 in ADMS).
   A point in that top window, `[a.downstream_route_measure, b.upstream_route_measure)`, lies on the
   unmapped segment. On main it also joined the mapped segment above and returned that segment's walk,
   not nothing, and on the branch it still does, because the LATERAL picks the higher start. The ADMS
   measurement this section reports is unaffected. Fix: scope the clause, e.g. "as it already did for
   a point on such a segment that no other segment holds", or drop "any other".
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (universal quantifier;
     a justification never measured)

No code defect seen. The fix commit's other wording holds.

## Part 1: round 4's 12 WRONG sentences, and every sentence on a line 5ca6a01 added

| # | Where (now) | Sentence as it stands | Verdict | How |
|---|---|---|---|---|
| P3 | task_plan.md:8 | Each feature then joins once per matching segment, so a SUM or COUNT(*) metric counts both segments' walks: exactly double where the two share their codes | VERIFIED | The walk takes only `ref`'s two codes (R/frs_aggregate.R:188-191), so equal codes give identical walks, and SUM / COUNT(*) add them. ADMS: 1,756 exact doubles; round 4 found 0 matching codes among the rest. Holds for a `where` that does not restrict `ref`; the next bullet covers link's restriction |
| P4 | task_plan.md:11 | Every overlap is under 1 cm | VERIFIED | round 4 province SQL: max 9.27 mm, 0 at or above 1 cm |
| P4b | task_plan.md:11 | ADMS and BULK together have 14,123 pairs: 13,313 between 1 um and 1 mm, 766 between 1 and 4.1 mm, 44 below 1 um | VERIFIED | re-run above (max 4.107 mm rounds to 4.1) |
| P4c | task_plan.md:11 | Province-wide: 1,563,719 pairs, 246 groups, 68,524 at 1 mm or more, largest 9.27 mm | VERIFIED | round 4 |
| P7 | task_plan.md:11 | A point from a segment's start up to the end of the segment below it is the one that hits it | VERIFIED | parenthetical cut; round 4: max 2 holders, the immediate predecessor |
| P20 | task_plan.md:24 | ...keep passing. (Corrected in Phase 2: the `fwa_stream_networks_sp ref` assertion now matches `fwa_stream_networks_sp s` and `) ref`.) | VERIFIED | ad9a009 (the Phase 2 commit) replaced the assertion with those two `expect_match()` calls; the correction says so |
| F3 | findings.md:44 | In these two groups every overlap is under 4.2 mm | VERIFIED | max 4.107 mm |
| F12 | findings.md:58 | Every segment on this line has wscode equal to localcode, so fwa_downstream() finds none of the line's own segments | VERIFIED | over-claiming parenthetical cut; rest is round 4's T7 |
| F28a | findings.md:85 | 3,531 of 11,520 segment starts have a different result: 3,522 with a different count, and the 9 below with no row | VERIFIED | re-run: 3,522 + 9, and 0 new-only rows |
| F28b | findings.md:85 | Of the 3,522, 1,756 old counts were exactly double, and the rest summed two different walks | VERIFIED | re-run 1,756; for the rest old != 2 x new, so the second walk differs from the first |
| F31 | findings.md:86 | The old query joined 4,398,030 rows and the new one 2,924,693, so 1,473,337 (33.5%) are gone | VERIFIED | re-run; the new rows are a subset (same candidates, one picked) |
| F32 | findings.md:87 | 9 points returned a row before and return none now | VERIFIED | re-run: 9 |
| F33 | findings.md:87 | Each sits at the start of a NULL-localcode segment (1100 x7, 1350 x2), and the overlap also put it in the mapped segment below, whose walk it used to borrow | VERIFIED | "float" cut; rest round 4 |
| F34 | findings.md:87 | It now resolves to its own segment, whose upstream walk finds nothing with a NULL local code, as it already did for any other point on such a segment | WRONG | finding 1 (first two clauses verified by round 4) |
| F35 | findings.md:87 | (A downstream walk from such a segment can still find rows...) | VERIFIED | round 4: 5 of the 9 |
| F36 | findings.md:87 | link resolves these the same way | VERIFIED | round 4: same LATERAL predicate and order |
| F38 | findings.md:90 | So among points at segment starts the miscount is common (3,531 of ADMS's 11,520) | VERIFIED | 3,522 + 9; the 9 borrowed a walk the fix defines as wrong |
| G5 | progress.md:11 | On main its upstream and downstream sums double; the link-form sums pass, as link's restriction is the workaround | VERIFIED | round 4 worktree run (4/787.6 vs 2/393.8; 974/400,716.1 vs 487/200,358.1; got_ref passes) |
| G17 | progress.md:23 | The test file goes from 3 to 8 indentation lints | VERIFIED | lintr re-run: 3 -> 8, all indentation_linter |

## Part 2: other added sentences stating the same facts

| # | Where | Fact | Verdict | How |
|---|---|---|---|---|
| S1 | R/frs_aggregate.R roxygen @details; man/frs_aggregate.Rd | segments overlap by up to about a centimetre; a point at or just above a start can also lie in the segment below | VERIFIED | round 4 (9.27 mm max, predecessor only) |
| S2 | roxygen / Rd | such a point takes highest ds, then lowest lfid | VERIFIED | code line 185 |
| S3 | roxygen / Rd | each feature counted once per point | VERIFIED | LIMIT 1; round 4 R5 |
| S4 | R/frs_aggregate.R:171-174 comment | segments overlap; a point there would match two and join each feature once per segment | VERIFIED | round 4 C2-C3 |
| S5 | test comment (live test, fixture) | a point at a's start lies in both ranges | VERIFIED | `n_hold == 2` passes (round 4) |
| S6 | test comment (features table) | on this line every wscode equals localcode, so fwa_downstream() finds none of the line's own segments | VERIFIED | round 4 T7 |
| S7 | test comment `want()` | each distinct feature once, walked from a | VERIFIED | joins `r.linear_feature_id = lfid_at` |
| S8 | task_plan.md:8 | a point at or just above that start matches two `ref` rows | VERIFIED | round 4 P2 |
| S9 | task_plan.md:31 | the new tests fail (doubled sums) before the fix | VERIFIED | round 4 worktree run |
| S10 | task_plan.md:34 | candidate set unchanged, every point that matched still matches one | VERIFIED | same predicate; the 9 still match a segment, they lose the walk |
| S11 | task_plan.md:34 | correction: can lose the borrowed upstream row, 9 of ADMS's starts | VERIFIED | re-run: 9 |
| S12 | task_plan.md:19 | Option 2 would leave every other caller silently wrong | VERIFIED | round 4 P17 |
| S13 | task_plan.md:57 | the live test fails on main with doubled sums, passes on the branch | VERIFIED | round 4 runs |
| S14 | findings.md:45 | group totals ADMS 3,693 ... MORR 8,354 | VERIFIED | round 4 |
| S15 | findings.md:51 | Errors row: fwa_downstream() finds none of the line's own segments | VERIFIED | as S6 |
| S16 | findings.md:55 | fixture overlap 0.7 mm; a point at a's start in both | VERIFIED | round 4 (0.710 mm) |
| S17 | findings.md:56-57 | main doubles: 4/787.6 vs 2/393.8; 974/400,716.1 vs 487/200,358.1 | VERIFIED | round 4 |
| S18 | findings.md:59 | link's form passes on main | VERIFIED | round 4 |
| S19 | findings.md:65 | link's output cannot change | VERIFIED | round 4 (identical predicate and order) |
| S20 | findings.md:71 | all six cached vignette points lie in one segment | VERIFIED | round 4 |
| S21 | findings.md:82 | about 40% faster | VERIFIED | arithmetic on the taken timings |
| S22 | findings.md:88 | every ADMS segment start resolves to its own segment (0 exceptions) | VERIFIED | round 4 |
| S23 | progress.md:17 | plan correction: the assertion now matches both parts | VERIFIED | ad9a009 |
| S24 | progress.md:21 | 3,522 counts corrected and 9 points on unmapped segments now returning no upstream row | VERIFIED | re-run; the two sets are disjoint |
| S25 | progress.md:21 | 6.7 s to 4.0 s | TAKEN | findings.md |
| S26 | progress.md:21 | the vignette's cached points each sit in one segment | VERIFIED | as S20 |
| S27 | progress.md:23 | R/frs_aggregate.R adds no lint | VERIFIED | round 4 (0 / 0) |

## Counts

Part 1: 19 sentences, VERIFIED 18, WRONG 1 (F34).
Part 2: 27 sentences, VERIFIED 26, TAKEN 1.
Total 46: VERIFIED 44 · WRONG 1 · TAKEN 1. One finding (fragile).
