## Checklist read

- `code-check-infra.md`: in full.
- `code-check-python.md`: in full.
- `code-check.md`: the prose of the 14 headings under Mechanisms, "Documentation Staleness" and "An assertion that matches an interpolated value cannot see the claim around it"; 23 headings not read.
- `code-check-r.md`: "A `data-raw/` script must load the source tree, not the installed package", "`on.exit()` at a script's top level never fires", "Verify a float-formatting fix in its consumer, not through `as.numeric()`", "Postgres row order is never fixed unless the query fixes it, ...", "`sprintf("%g", x)` writes `Inf` and `NA` into SQL as bare words, ..."; 137 not read.
- `code-check-spatial.md`: the FWA headings ("FWA `upstream_route_measure` misses the next segment's start", "FWA main flow is not edge type 1000 alone", "FWA lookup area follows watershed codes, ...", "A relation between FWA watershed codes is not a place") and "A name is not a key"; 98 not read.
- `code-check-shell.md`: none (the diff has no shell code); 79 not read.
- Diff and changed files read from file (`planning/active/review-plan.md` not read); index read in part (headings searched).

## Findings

The truth-table rows match the function bodies and the logs, the confluence counts match `counts.tsv`, and the `CLAUDE.md` note holds. The script was not run and neither were the tests. The problems are in the prose.

- **[severity: bug]** `research/fwa_upstream_predicate.md`:159-162 and `R/utils.R`:1059-1063: the sentences say more callers drop these rows than do.
  - `frs_network_upstream()`, `frs_network_downstream()`, `frs_network_prune()` and the stream path of `frs_network()` add the guards only under `!include_all && .is_fwa_stream_table(table)`, that is, only when the table is `fwa_stream_networks_sp` (`R/frs_network.R`:339, `R/frs_network_upstream.R`:71, `R/frs_network_downstream.R`:60, `R/frs_network_prune.R`:97). Over a working table or any other, nothing is dropped. Only the waterbody path guards unconditionally (by default).
  - The research sentence then sets these against "the callers of the longer form", which reads as if the 4-argument callers are guarded. The access check in `frs_habitat_classify()`, `frs_classify(breaks = )`, `frs_aggregate()`, `frs_feature_index()` and both `frs_habitat_connect()` steps apply no guard.
  - `R/utils.R` says "so network traversals carry these predicates", which is over-broad in the same way.
  - Why it matters: a fixture on its own table, with a no-local-code or placeholder row, would expect the row dropped and get it back.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** `research/fwa_upstream_predicate.md`:189: "A row with no local code gives NULL" is false.
  - It gives NULL only when the row's watershed code sorts above the cluster's and is not under it. Otherwise the tributary test is already FALSE and the result is FALSE.
  - Measured read-only on the local fwapg: `fwa_upstream(subpath('200',0,-1),'200','100.300000',NULL)` is FALSE, the same call with cluster `100` and row `100.300000` is FALSE, and with row `900.100000` it is NULL.
  - The whole `.frs_cluster_up_pred()` statement can also be TRUE for such a row, through its first (measure) call. The file's own missing-codes table shows this for a row on the cluster's own line or on a tributary.
  - `confluence.tsv` has one no-local-code case, the sorting-above one, so the logs cannot show the FALSE.
  - **Rule:** none

- **[severity: bug]** `research/fwa_upstream_predicate.md`:118-119: "their tests check one result mode against another" is false for part of the tests it covers.
  - `tests/testthat/test-frs_network_features-live.R` compares the downstream walk against a bcfishpass reference table. Its two `direction = "upstream"` tests assert only shape and non-emptiness. No test in that file compares result modes.
  - Upstream is the direction this sentence is about. It is the reason given for leaving these walks out of the "no test relied" check. The conclusion still looks right for those two tests, but for a different reason.
  - `planning/active/findings.md`:85 says the same of both files.
  - **Rule:** none

- **[severity: fragile]** `research/fwa_upstream_predicate.md`:11-12: the caller table leaves the confluence step of `frs_cluster()` out of the 4-argument row.
  - `.frs_cluster_up_pred()` makes a 4-argument call, as line 185 of the same file says.
  - The table lists `frs_cluster()` only under the longer form, so a fixture author reading it would not expect the code-only rule to apply there.
  - **Rule:** none

- **[severity: fragile]** `data-raw/fwa_upstream_checks_423.R`:188: the comment "`o` is the first argument's segment" names a variable that does not exist.
  - In that block the first argument is `a` (in `both(name, fun, a, b, ...)`). The only `o` in the script is the SQL alias for the other rows in `section_counts()`.
  - **Rule:** none

Private-text check over the added lines (home paths, host names, addresses, private repository names): nothing found.
