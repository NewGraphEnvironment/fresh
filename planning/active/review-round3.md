## Checklist read

- `code-check-infra.md`: in full.
- `code-check.md`: the prose of all 14 H3 sections under "Mechanisms" (table rows skipped), plus "Documentation Staleness", "Firewall Defaults", "Credentials", "Secrets in Committed Files", "Process Visibility", "Bare `y`, `n`, `on`, `off`, `yes`, `no` are booleans in YAML 1.1" and "A link to a repo-hosted artifact must be *tracked*, not merely present". The other 18 H3 sections were not read.
- `code-check-r.md`: "Two repos pinning the same remote at different tags is an unsolvable install" and "Inserting a helper between a roxygen block and its function rebinds `@export`". The rest were not read; the diff adds no R.
- `code-check-shell.md`: none read; the diff adds no shell script.
- `code-check-spatial.md`: none read; the diff has no spatial code.

Index, diff and changed files read from file, with one limit: in `planning/backlog.md` I read what the diff shows, the Moves table and batch 14, and not the older batches' sections.

## Clean

No issues found.

## The mechanism behind round 1's finding, and each place it reaches

A scope sentence written from the one consumer the issue names, not from the population of consumers. Each such sentence in the live text (`planning/backlog.md` and #412, which agree), with its population listed:

| sentence | population searched | result |
|---|---|---|
| batch 21, "found no other taker of the three" (changed once already, in round 1's fix) | organisation code search for each name; tracked R, Rmd, qmd, shell, Python and YAML files of the sibling checkouts on this machine | holds: `knw_compare_rules()` in knowledge is the only one outside link, and checkouts of link older than v0.115.1 still take them, which the batch says |
| batch 21, "link's tests, though not its `R/`, still take two other fresh internals" | link at v0.116.0: `R/`, `tests/`, `data-raw/`, `man/`, `RUNBOOK.md` | holds. link's `data-raw/` also reaches two internals (`.frs_rule_to_sql`, and one in a kept log), which the sentence does not claim to cover and this move does not remove |
| batch 21, "retired here" against every internal knowledge takes | the four calls NewGraphEnvironment/knowledge#531 lists | only `.frs_near_river_specs()` is among the three |
| batch 21, "those five change only if one of the two folds" | every use of the two names in the tree | five files, as listed |
| batch 24, "no other repo calls either function" | the same two searches, for both exports and `.frs_thr_label()` | holds in code |
| batch 24, "only its two tests and two help examples call it" | `git grep` | holds |
| batch 24, "every page of the `habitat` family lists both functions" | 26 `@family habitat` tags, 26 help pages naming them | holds |
| batch 25, who needs the wider bind | code and documents that start fresh's compose file or name its port | none found; every one reaches the database on its own machine or inside the container |
| batch 25, "the login is written in" three places | the compose file | holds |
| Lanes, "every move but 13 and 18 is merged" | the 19 rows of the Moves table | holds |

## Probed and held

- **Batch 24 built on a copy.** With both functions, `.frs_thr_label()`, their exports and the two tests removed from a copy outside the repo, the habitat, working-schema, table-name, link, utils and SQL baseline tests ran with no database: 860 expectations, 0 failures, 0 errors, 108 tests skipped. So no scan or count in the suite needs a file the `Touches` line lacks. The live tests did not run.
- **Batch 24 against #407.** #407 also asks to keep any check that covers `frs_habitat_predicates()`. The batch does not repeat that, and nothing is lost: the floor on lakes and reservoirs, no floor, and no lake rule are each already tested on `frs_habitat_predicates()` in `tests/testthat/test-frs_habitat_predicates.R` (lines 142 to 204).
- **Batch 21 against #387.** All four of its tasks are in the scope, the `Touches` line and "Done when", or in #412's "#387's list is the scope". link's list names the three at v0.115.0 and none at v0.115.1; the floor there is fresh 0.62.0; v0.115.1 is dated 2026-12-24. The workflow runs the pull request's own copy of `link_tests.R` for both sides, so the list and the comparison can go together.
- **Batch 25 against #409.** Every ask is in the batch. All four renders were repeated on a copy with Compose 2.15.1 and match, the refusal included; an empty `FRESH_DB_BIND` also gives loopback. Under the present file a bare port renders with no `host_ip` and the address form renders on loopback, so the order given (checkout, value, `up`) is the safe one.
- **Backlog parser.** `lanes` gives `FREE 13 18`, `next` and `free` give #412, `members` reads #387, #407 and #409 in batches 21, 24 and 25, and `prwaits` is empty.
- **Umbrella against file.** The three `Touches` lines are identical, and the gates and "Done when" agree. The backlog is byte-identical to the copy this round was given.
- **Private text.** The added lines were searched for private repository names, host names, home paths, local environment files, tunnel ports and network addresses. Only loopback and the all-interfaces address were found.
