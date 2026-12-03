## Checklist read

Read in full: the prose of all fourteen H3s under `## Mechanisms` in code-check.md (table rows skipped). From the index I also read the headings that match this round: writing.md "State each claim by the code's definition" and "Check that each guard covers the set its sentence names" (index lines only), agent-operations "Documents that share an ancestor corroborate nothing". I did not read the other 384 index headings, which cover shell, infra, spatial, R-language and cartography traps that this diff does not touch. Index read from file.

## Findings

- **[severity: fragile]** R/frs_habitat.R:1319-1325 (`@param known_species`, `@param known_upstream`, both in man/frs_habitat_connect.Rd) — what the docs promise holds only for a species whose `cluster_direction` is `"both"`. `known_species` says the species' "rearing cluster takes the trigger". `known_upstream` says a species left out of it still takes the trigger in "their downstream check and the segments that are themselves known spawning". The body (R/frs_habitat.R:1421-1434) passes `connect_extra_upstream = sp %in% known_upstream` to `frs_cluster()`, and what that does depends on the direction:
  - `"upstream"`: `frs_cluster()` sets `extra_up <- NULL` (R/frs_cluster.R, `extra_up` and the `direction == "upstream"` branch), and that mode runs no downstream check or phase-1 protection. So a species in `known_species` but not in `known_upstream` gets no trigger at all. This direction is reachable without anyone choosing it: R/frs_habitat.R:1423 falls back to `"upstream"` when `cluster_direction` is NA, so a caller's `params_fresh` that sets `cluster_rearing = TRUE` with the direction left blank lands here.
  - `"downstream"`: the extra rows feed only `has_connect` on the trace from the cluster minimum downstream. A known-spawning segment elsewhere inside the cluster protects nothing. The phase-1 protection the doc describes exists only in `.frs_cluster_both()` (`p1_extra`). `frs_cluster()`'s own `@param connect_extra` states that limit correctly ("In `"both"` mode its segments are also protected"). `frs_habitat_connect()` repeats the scope without it, so this is a scope stated in two places with the narrowing kept in only one of them.

  Why it matters: a caller who passes `known_upstream = "BT"`, as the doc's bcfishpass recipe does, on parameters whose other species cluster upstream-only gets no known-spawning trigger for those species. Nothing warns. The bundled CSV sets every clustered species to `"both"`, and every case in tests/testthat/test-frs_habitat_connect.R uses `cluster_direction = "both"` (line 88). So the enumeration's verdict "holds (code, tests)" for these two `@param`s rests on fixtures that all share the one direction where the sentence is true. Fix: qualify both `@param`s (and the "Known spawning" paragraph's recipe) to `"both"`, or say what each direction takes.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

## Checked and holding (not findings)

- Overlap wording ("ends more than 1 cm above the range's start and starts more than 1 cm below its end") against `.frs_range_pred()`: `s.upstream > k.downstream + 0.01 AND s.downstream < k.upstream - 0.01`. It is exact. All four copies (overlay Range rules, overlay `@param range_mode`, `.frs_range_pred` doc, NEWS #178) read the same, and a grep of R/, man/, NEWS, vignettes, README, CLAUDE.md and data-raw/ finds no other copy. The not-nested example (`[200.1, 200.4]` against `[100, 200]`) evaluates as stated under both rules.
- `frs_habitat_connect()` description, the three checks:
  - Rearing needs a `params_fresh` row with `cluster_rearing` and `params[[sp]]$rules` non-NULL. It holds.
  - Spawning needs a spawn rule with `requires_connected` and `cluster_spawning`. It holds.
  - Buckets run in a second loop that reads no `params_fresh` and need only a rear L or W rule with `requires_connected: spawning` (the first rule of that type, through `.frs_find_waterbody_rule`). It holds.
- NEWS #219: BT has rules in the bundled YAML, so `frs_habitat()` does run its new rearing cluster. Classify reads `spawn_gradient_min` from `params_fresh`. The old CSV had 0.0025 for every species and BT `cluster_rearing = FALSE`. It holds.
- NEWS #189 "given the same parameters ... send the same SQL": the `contain` predicate text and `.frs_truthy_sql()` are byte-equal to the strings they replace. It holds.
- CLAUDE.md "seven formals link pins": link `origin/main` R/lnk_preflight_fresh.R lists `.frs_run_connectivity`'s formals. It holds.
- Vignette: the scenarios chunk draws 0% (baseline), 0.25, 0.5 and 0.75%, so "The scenarios below show what raising that floor does" holds.
- Candidate set rebuilt from `git diff -U0 17b17718`: 229 added roxygen lines (225 plus the 4 net that 0b98effd adds) and 19 comment lines, which matches the enumeration.
