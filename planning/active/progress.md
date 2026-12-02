# Progress — frs_aggregate() double-counts a point that sits where two FWA segments overlap (#333)

## Session 2026-12-02

- Plan-mode exploration — phases approved by user
- Created branch `333-frs-aggregate-double-counts-a-point-that` off origin/main
- Scaffolded PWF baseline from issue #333 with approved phases
- Next: start Phase 1

## Phase 1, 2026-12-02
- Completed: a unit test for the one-segment LATERAL, and a live overlap test (upstream, downstream, link's `where` form). It fails on main with every sum doubled.
- Commits: 5345d15
- Next: the fix

## Phase 2, 2026-12-02
- Completed: `frs_aggregate()` resolves `ref` with `CROSS JOIN LATERAL ... ORDER BY s.downstream_route_measure DESC, s.linear_feature_id LIMIT 1`. Roxygen gains `@details`, and `where` now names `p` and `ref`. The test file's 24 assertions pass against the local fwapg.
- Plan correction: one existing assertion matched `fwa_stream_networks_sp ref`, which the LATERAL changes to `... s ... ) ref`. It now matches both parts.
- Next: link's suite, the vignette check, the cost measurement
