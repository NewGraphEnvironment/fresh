## Outcome

`research/fwa_upstream_predicate.md` said the forms of `FWA_Upstream()` that take measures fall
back to the 4-argument rule across blue lines. They do not: the longer form has its own
cross-line test, which needs a larger local code where the watershed codes match, and leaves out
a second line carrying the same codes. The file is rewritten from the installed function bodies,
with every truth-table row and count written by `data-raw/fwa_upstream_checks_423.R`. No test
relied on the old sentence. The `CLAUDE.md` note on stream guards and the
`.frs_stream_guards()` comment no longer say the traversal functions always drop placeholder and
no-local-code segments. No behaviour changed; whether fresh guards the confluence step of
`frs_cluster()` is open in #428.

## Measurement

On a local fwapg (PostgreSQL 17.5), 2026-12-31:

- 328,961 segments have no local code and 208,189 carry a placeholder `999.*` watershed code.
- 569 segments have a local code that is neither their watershed code nor under it; 172 of them
  are upstream of themselves in the 8-argument form. This was not expected: the tables and the
  consequences in the research file now state it as their premise.
- 3,754 segments in 35 watershed groups have a one-label watershed code and start within 10 m of
  their mouth; in 7 of those groups another river passes the confluence step's test.
- The suite, on the finished tree before the review fixes: 66 files, 0 failed, 7 skipped,
  4,010 passed.

`/code-check` ran six rounds (`review-verdict.md`). Wrong turns it caught: a sentence on which
queries add the stream guards was written wider than the code twice and then cut; a sentence
said two forms differ only as TRUE against NULL, where FALSE against NULL occurs too; several
table consequences were stated for every code pair before the 569 rows were counted.

The probe behind "no test relied on it" is `probe_423.R`.

## Evidence

`data-raw/logs/fwa_upstream_423/`

Closed by: the pull request for branch 423-re-verify-research-fwa-upstream-predicat
