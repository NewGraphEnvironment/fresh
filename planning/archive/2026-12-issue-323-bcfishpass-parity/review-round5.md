## Checklist read

Read in full: the prose of all fourteen H3s under `## Mechanisms` in code-check.md (table rows skipped), plus code-check.md "Zero-length, empty, and unset are three different things" and code-check-r.md "Read-back shape must match write-back shape". From the index I used the index lines alone for writing.md "Check that each guard covers the set its sentence names" and "State each claim by the code's definition". I did not read the other ~390 index headings (shell, infra, spatial, cartography and R-language traps this diff does not touch). Index read from file.

## Findings

- **[severity: fragile]** R/frs_habitat.R:1331 (`@param known_upstream`, copied into man/frs_habitat_connect.Rd), and planning/active/review-enumeration.md "Corrected after round 4". The text says `"upstream"` is "the default when `cluster_direction` is empty". The code (R/frs_habitat.R:1429) only falls back to `"upstream"` when the value is `NA`, through `is.na(fp$cluster_direction)`. A blank cell in a CSV is not `NA` when it is read the way this package documents and does it: with `utils::read.csv()`, which is what `frs_habitat()` (R/frs_habitat.R:309), `frs_habitat_classify()` and the `@examples` here use. A character column holding a blank comes back as `""`, so `is.na("")` is FALSE, `dir` is `""`, and `frs_cluster()` stops with `direction %in% c("upstream", "downstream", "both") is not TRUE`. Measured: `read.csv()` of the bundled `parameters_fresh.csv` gives `""` for the six species with no `cluster_direction` (CM, CT, DV, KO, PK, RB), and `is.na()` is FALSE for every row. A two-row CSV with `XX,TRUE,` (direction left blank) reaches `frs_cluster()` as `""` and raises the error above. The path the sentence describes exists only for a value that really is `NA`: a `data.frame` built with `NA`, a CSV read with `na.strings = ""`, or a column blank in every row, which `read.csv()` reads as logical `NA`. This repeats round 4's premise ("a caller's params_fresh that sets `cluster_rearing = TRUE` with the direction left blank lands here"), which was itself wrong. The fallback code was there before this branch. The new sentence is what promises a blank cell works. `data-raw/parameters_fresh.R` writes `NA` out as `""` (`na = ""`), and the documented reader does not turn it back into `NA`. Fix: say "when `cluster_direction` is `NA`", or make the code treat `""` as missing.
  - **Rule:** code-check.md "Zero-length, empty, and unset are three different things"; code-check-r.md "Read-back shape must match write-back shape"

- **[severity: fragile]** R/frs_habitat.R:1294-1304 (the bcfishpass recipe paragraph, copied into man/frs_habitat_connect.Rd), and the NEWS.md #189 bullet. Both say `known_species = c("BT", "CH", "CO", "ST", "WCT")` with `known_upstream = "BT"` "reproduces" bcfishpass ("so a caller can reproduce bcfishpass" in NEWS), and then list "three differences" that remain. Whether that holds also turns on `range_mode`, and neither text says so. The default, `"contain"`, is exact containment. bcfishpass joins known habitat with both sides rounded to the metre, which is `"contain_round"`; the overlay's Range rules and NEWS #178 say so, and so does the accepted premise of this review. Under the default, a known range whose end sits a fraction of a metre off a segment end does not take that segment, while bcfishpass's join does. That makes a fourth difference the paragraph does not list. The `@examples` call passes `range_mode = "contain_round"`, but the prose recipe names only the two species arguments. This is the same mechanism as rounds 3 and 4, on another parameter: the recipe was checked with `range_mode` held at the value the example uses. Fix: add `range_mode = "contain_round"` to the recipe in both places, or list the default join as a difference.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a remedy the caller will run, checked for one input)

- **[severity: fragile]** R/frs_habitat.R:1295-1296 and NEWS.md #189 bullet, both added in fbfc954f: "as the bundled parameters cluster every species". `inst/extdata/parameters_fresh.csv` has `cluster_rearing = TRUE` (all `"both"`) for six of its twelve species (BT, CH, CO, SK, ST, WCT). The other six (CM, CT, DV, KO, PK, RB) have `cluster_rearing = FALSE` and no direction, so they are not clustered at all. The intended claim, that every species the bundled parameters cluster is clustered in both directions, holds. The sentence as written says every bundled species is clustered, and that is false for half the table. Fix: "as the bundled parameters cluster every species they cluster", or "every clustered species".
  - **Rule:** writing.md "Check that each guard covers the set its sentence names"

## Task 1: fbfc954f against each `cluster_direction`

Dispatch (R/frs_cluster.R:196-237): `extra_up <- if (connect_extra_upstream) connect_extra else NULL`.
- `"both"`: `.frs_cluster_both()` gets `connect_extra` and the flag. Phase 2 takes the extra rows only when the flag is set (`p2_extra`). Phase 3 always takes them (`p3_open`/`p3_close`). Phase 1 protection always applies (`p1_extra`, built on `has_extra` alone).
- `"upstream"`: `.frs_cluster_upstream()` gets `extra_up`. That is NULL when the flag is off, and then the SQL is today's text: no trigger at all.
- `"downstream"`: `.frs_cluster_downstream()` gets `connect_extra` whatever the flag says (`dn_close`). There is no phase-1 protection.
- NA: `frs_habitat_connect()` maps it to `"upstream"` (R/frs_habitat.R:1429). A blank CSV cell is not NA (finding 1).

What each changed sentence says, against that:
- `@param known_species` ("in the checks `known_upstream` and the species' `cluster_direction` allow"): holds for all three.
- `@param known_upstream`: for a species left out of `known_upstream`, `"both"` keeps the downstream check plus self-protection, `"downstream"` keeps the downstream check, and `"upstream"` keeps nothing. That matches the dispatch. Only the parenthetical about the default is wrong (finding 1).
- Recipe paragraph and NEWS, scoped to `"both"`: the direction scope holds. The `range_mode` scope and "every species" do not (findings 2 and 3).

The new test (tests/testthat/test-frs_habitat_connect.R:147-171) pins what it says. Run in a scratch worktree against the local fwapg, all six tests in the file pass (21 expectations). Mutation: in `frs_cluster()`'s upstream branch, `connect_extra = extra_up` → `connect_extra = connect_extra`. The new test then fails (1 failed, 1 passed), and the other five stay green. So the new test alone catches it. The worktree has been removed.

## Task 2: parameters the branch's R/ code branches on

The branching parameters, from `git diff 17b17718...HEAD -- R/`:
- `range_mode`: overlay, `.frs_range_pred`, `.frs_known_segments`, `frs_habitat_connect`
- `bridge` NULL or set: overlay
- `lfid`: overlay `.frs_lfid_pair`, `frs_cluster` `.frs_lfid_pair`, `.frs_known_segments` (bridge columns)
- `connect_extra` NULL or set
- `connect_extra_upstream`
- `direction` / `cluster_direction`, NA included
- `known` NULL or set
- `known_species` NULL or set
- `known_upstream` NULL or set
- `cluster_rearing`, and `params[[sp]]$rules` NULL or set
- `sp_known` empty or not
- `known_col`, and the indicator values (`.frs_truthy_sql`)

Prose whose truth depends on one of these without saying so: findings 1 (`cluster_direction`, blank against NA) and 2 (`range_mode` in the bcfishpass recipe). The rest hold:
- `@param connect_extra` and `@param connect_extra_upstream`: lfid and direction both stated.
- `.frs_known_segments` doc: lfid ("carried when it has one").
- `@param table`: "when `known` is given". The column check runs whenever `known` is set, even when `sp_known` is empty, which the sentence allows.
- `@param known` "An empty table changes nothing".
- The NULL defaults of `known_species` and `known_upstream`.
- The `range_mode` docs in the overlay and connect.
- NEWS #178 and NEWS #219 (BT rules present in the bundled YAML).
- The CLAUDE.md lines and the vignette lines.

One thing that looks like a problem and is not: downstream mode's `EXISTS` reads `s.linear_feature_id` whether or not `lfid` is set. That predates the branch (the `has_connect` `EXISTS` already did it), so it is not a finding.
