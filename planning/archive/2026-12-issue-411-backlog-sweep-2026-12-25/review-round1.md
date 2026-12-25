## Checklist read

- `code-check-infra.md`: in full.
- `code-check.md`: the prose of all 14 H3 sections under "Mechanisms" (table rows skipped), plus "Documentation Staleness", "Bare `y`, `n`, `on`, `off`, `yes`, `no` are booleans in YAML 1.1", "Process Visibility", "Secrets in Committed Files", "Firewall Defaults", "Credentials". 19 other H3 sections not read.
- `code-check-shell.md`: opening parts of "`gh` CLI" and "Git plumbing calls whose default answers a different question" (long bullets were cut in my read). 75 not read; the diff adds no shell.
- `code-check-r.md`: opening part of "Two repos pinning the same remote at different tags is an unsolvable install". 137 not read; the diff adds no R.
- `code-check-spatial.md`: none of 103; the diff has no spatial code.

Index, diff and changed files read from file, with two limits. The index: the 86 headings that the repo's own `CLAUDE.md` index lacks were read from the index file, the rest as that `CLAUDE.md` carries them. The changed files: the seven were read through the diff, which holds the six new ones whole; in `planning/backlog.md` I also read the introduction, the Moves and Order tables and sections 14, 20, 21, 24 and 25, and not the older batches' sections.

## Findings

- **[severity: bug]** planning/backlog.md:254 (batch 21; the same scope in umbrella #412, Batch 21, "To decide at the gate" and "Done when") — the batch treats link as the only taker of the three internals, and it is not. `NewGraphEnvironment/knowledge` (public) takes one of them in package code: `R/compare_rules.R` line 162, `specs_of <- utils::getFromNamespace(".frs_near_river_specs", "fresh")`, called on the next line, inside the path of its exported `knw_compare_rules()` (read at its default branch, commit e0c57f43, 2026-12-25). Its `DESCRIPTION` asks for `fresh (>= 0.54.0)` with an unpinned `Remotes:` entry, so its next install takes whatever fresh `main` holds.
  - Why it matters: batch 21 offers folding `.frs_near_river_specs()` into its export, and #387 describes that internal as having one caller. A session that folds it, runs link's suite, and names link v0.115.1 as "the oldest link that runs on this fresh" meets every "Done when" here and still breaks that function with an object-not-found error. Neither the batch, the umbrella nor `findings.md` records a search of the organisation for these three names; the code search in the **Verified:** paragraph covered only `frs_habitat_species()` and `frs_habitat_partition()`.
  - Extent: an organisation code search for each of the three names found no other taker in code outside fresh. `.frs_habitat_models()` and `.frs_sql_num()` have none, and link's `R/` at v0.116.0 calls the exports.
  - What would settle it: name this caller in batch 21 and in #412, and make folding `.frs_near_river_specs()` wait until it calls `frs_near_river_specs()` (the same arguments, and both models it passes are accepted), or keep that internal and give this as the reason.
  - **Rule:** code-check.md "Written data outlives the fix"

## Probed and held

- **Parser**, on a copy: `next` and `free` give #412, `lanes` gives `FREE 13 18`, `members` reads #387, #407 and #409 in batches 21, 24 and 25, `prwaits` is empty, `unplaced` returns only #411 (the sweep's own issue, exempt), and `tick 412` ticks the row and all three carry lines. No `#9901` is left in `planning/backlog.md`.
- **Umbrella against file:** the `Touches` lines of batches 21, 24 and 25 are identical in both. Batch 24's "Done when" in the file omits the `NEWS.md` entry that #412 and #407 list, but the same paragraph requires it, so it is not reported.
- **Batch 21:** link's list names three internals at v0.115.0 and none at v0.115.1, v0.115.3 and v0.116.0; the fresh floor at v0.115.1 is 0.62.0; v0.115.1 was released 2026-12-24. link's tests take `.frs_state` and `.frs_range_pred`. The callers named in fresh match `git grep`. The workflow runs the pull request's own copy of `link_tests.R`, so removing the list and the comparison together passes.
- **Batch 24:** the callers of `frs_habitat_species()`, `frs_habitat_partition()`, `.frs_thr_label()` and `frs_habitat_access()` are as written, and every tracked file outside `planning/` that names either function and would need an edit is on the `Touches` line. The live test's fixtures are as described.
- **Batch 25:** all four renders were repeated with `docker compose config` on a copy of the compose file and match, the refusal included. The present file with an address in `FRESH_DB_PORT` does render on loopback, so the order given (checkout, value, `up`) is the safe one. The three places the login is written, and the `unset` line, are as described.
- **Lanes and waits:** every move but 13 and 18 is ticked; batch 14's `Touches` shares no file with move 18; the fwapg checks behind move 13 and #265 are both open. 16 issues were open besides #412.
- **Private text:** the added lines were searched for private repository names, host names, tunnel ports, home paths, local environment files and network addresses; nothing found beyond loopback and the all-interfaces address.
