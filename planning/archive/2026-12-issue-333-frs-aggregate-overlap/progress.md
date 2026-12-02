# Progress — frs_aggregate() double-counts a point that sits where two FWA segments overlap (#333)

## Session 2026-12-02

- Plan-mode exploration — phases approved by user
- Created branch `333-frs-aggregate-double-counts-a-point-that` off origin/main
- Scaffolded PWF baseline from issue #333 with approved phases
- Next: start Phase 1

## Phase 1, 2026-12-02
- Completed: a unit test for the one-segment LATERAL, and a live overlap test (upstream, downstream, link's `where` form). On main its upstream and downstream sums double; the link-form sums pass, as link's restriction is the workaround.
- Commits: 5900a0a
- Next: the fix

## Phase 2, 2026-12-02
- Completed: `frs_aggregate()` resolves `ref` with `CROSS JOIN LATERAL ... ORDER BY s.downstream_route_measure DESC, s.linear_feature_id LIMIT 1`. Roxygen gains `@details`, and `where` now names `p` and `ref`. The test file's 41 expectations pass against the local fwapg.
- Plan correction: one existing assertion matched `fwa_stream_networks_sp ref`, which the LATERAL changes to `... s ... ) ref`. It now matches both parts.
- Next: link's suite, the vignette check, the cost measurement

## Phase 3, 2026-12-02
- Completed: link's suite on main and the branch is identical (1,676 tests, 7,367 passes, 0 failed). The vignette's cached points each sit in one segment. Cost across ADMS's 11,520 segment starts: 6.7 s to 4.0 s, with 3,522 counts corrected and 9 points on unmapped segments now returning no upstream row. Filed link#564.
- Plan correction: NEWS has no development heading here (the release commit writes the entry), so the bullet goes in the PR body.
- Lint, per file against main: R/frs_aggregate.R adds none. The test file goes from 3 to 8 indentation lints.
- Next: full suite, /code-check branch

## Phase 4, 2026-12-02
- Completed: fresh's full suite against the local fwapg: 0 failed, 2,968 passed, 6 skipped. `/code-check branch`: 5 rounds, ended on an enumeration (verdict in review-verdict.md). Code findings: none. Help-page findings: the overlap size (round 1) and the no-row sentence (rounds 2 and 3, cut back to its definition). Planning-note findings: a host line (folded into the baseline commit) and claims stated wider than the set measured (rounds 3 to 5).
- Next: /planning-archive, /gh-pr-push
