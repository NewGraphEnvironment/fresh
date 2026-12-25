## Checklist read

- `code-check-infra.md`: in full.
- `code-check.md`: the prose of all 14 H3 sections under "Mechanisms" (table rows skipped), plus "Documentation Staleness", "Firewall Defaults", "Credentials", "Secrets in Committed Files", "Process Visibility", "Bare `y`, `n`, `on`, `off`, `yes`, `no` are booleans in YAML 1.1" and "A link to a repo-hosted artifact must be *tracked*, not merely present". The other H3 sections were not read.
- `code-check-r.md`: "Two repos pinning the same remote at different tags is an unsolvable install", "pak Behavior", "Reproducibility". The rest were not read; the diff adds no R.
- `code-check-shell.md`: none read; the diff adds no shell script.
- `code-check-spatial.md`: none read; the diff has no spatial code.

Index, diff and changed files read from file, with three limits. The index: the headings that the repo's own `CLAUDE.md` index lacks were read from the index file, the rest as that `CLAUDE.md` carries them. The diff was read as `git diff` prints it, after checking it is byte-identical to the diff file. In `planning/backlog.md`, the older batches' sections were not read, apart from 14 and 23.

## Clean

No issues found.

## Probed and held

- **Round 1's fix (the second taker of `.frs_near_river_specs()`):** true, and the same in batch 21, #412, #387 and NewGraphEnvironment/knowledge#531. At that repo's default branch (e0c57f43), `knw_compare_rules()` takes the internal at `R/compare_rules.R` line 162. Its `DESCRIPTION` has a floor of `fresh (>= 0.54.0)` and an unpinned `Remotes:` entry. The three other internals #531 lists are at the lines it gives, and move 18 removes none of them. An organisation code search for each of the three names found no other taker in code.
- **Batch 21's "Done when" with that fix:** it can be met whether or not knowledge#531 has landed, because an internal may be "kept with its reason".
- **Batch 21, the rest:** link's list names three internals at v0.115.0 and none at v0.115.1, v0.115.3 and v0.116.0; the fresh floor at v0.115.1 is 0.62.0. In link, `R/` takes no fresh internal, and the tests take the two named. The callers in fresh, and the files that read the list, match `git grep`, and all are on the `Touches` line.
- **Batch 24, outside dependence:** none. No other repo's code calls `frs_habitat_species()`, `frs_habitat_partition()` or `.frs_thr_label()`. The callers and mentions in fresh are as written, and every tracked file outside `planning/` that names either exported function is on the `Touches` line, past `NEWS.md` entries aside. The live test's fixtures and the users of `frs_habitat_access()` are as described.
- **Batch 25, outside dependence:** no other repo's code that was searched needs the wider bind. link's documented steps start the database from this compose file and reach it on the same machine or inside the container. A checkout with an address in `FRESH_DB_PORT` is the one case that stops, and the batch gives its order and carries it as an owed step.
- **Batch 25, the renders:** all four were repeated with `docker compose config` on a copy of the compose file (Compose 2.15.1) and match, the refusal included. The three places the login is written, and the README's `unset` line, are as described.
- **Umbrella against file:** the `Touches` lines of batches 21, 24 and 25 are identical in both, and the gates and "Done when" agree.
- **Backlog parser:** `lanes` gives `FREE 13 18`; `next` and `free` give #412; `members` reads #387, #407 and #409 in batches 21, 24 and 25; `prwaits` is empty; `tick 412`, on a copy, ticks the row and all three carry lines.
- **Private text:** the added lines were searched for private repository names, host names, home paths, local environment files, tunnel ports and network addresses. Only loopback, the all-interfaces address and the README's own example port were found.
