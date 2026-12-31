# Review round 2: #430

## Checklist read

- `code-check-infra.md`: in full.
- `code-check-python.md`: in full.
- `code-check-r.md`: "pak Behavior", "Reproducibility", "Two repos pinning the same remote at different tags is an unsolvable install", "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared", "`load_all()` refuses an installed dependency below the `Imports:` floor, so measure old-against-new from a frozen worktree"; 137 of 142 not read.
- `code-check-shell.md`: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "Assert capabilities, not versions — a tool upgrade can remove one silently", "A failed `git fetch` leaves the comparison you make next reading stale refs", "A failed `cd` lets every later command run in the directory you were already in", "`a && b || c` runs `c` when any step before the `||` fails", "An Actions `run:` step with no `shell:` has no `pipefail`"; 73 of 79 not read.
- `code-check-spatial.md`: no heading names anything in this diff; 103 of 103 not read.
- `code-check.md`: the prose of all 14 mechanisms, table rows skipped, and "Adopting Existing Config", "Test the cold/create path of idempotent code, not just the warm no-op", "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it", "Secrets in Committed Files"; 20 of 39 not read.

index, diff and changed files read from file

## Clean

No issues found.

## What was checked

Numbers, each walked to its source:

- `v0.25.2` (`DESCRIPTION`, `NEWS.md`): link's `Remotes:` on its default branch reads `gq@v0.25.2`, at v0.127.0. The tag exists, and its `DESCRIPTION` says 0.25.2.
- "two vignettes": `gq::` is called in `vignettes/fwa-network-query.Rmd` and `vignettes/subbasin-query.Rmd`, and nowhere else in the tracked files.
- `findings.md`: solved again from the two `DESCRIPTION` files with the workflow's package list. With the tag, 190 packages and `gq` 0.25.2; with main's untagged entry, refused with the message quoted. The last passing run reports 1894 tests, 0 failing, 317 skipped, on each side.

Clauses over a set, member by member:

- "pak takes one ref per `Remotes:` package": the refusal above, and the failed run's log at the same step.
- "installs both packages' dependencies in one step": one `setup-r-dependencies` step, on link's checkout plus `deps::../fresh-pr`. The action's default is `"all"`, so suggested packages are included.
- "the workflow reads link's default branch": the first link checkout gives no `ref:`, and the second is pinned to the first's sha.
- "fails on every pull request at the install step" until fresh's tag follows: the step runs on each pull request with no condition. The one that brings fresh's tag level is what ends it, as the sentence says.
- "the two move together": fresh names only `gq` in `Remotes:`. link names four packages; of the three others, only `wet` names `gq`, with no tag, and pak does not follow it, as the solve shows.
- link's own installs do not read fresh's `gq` tag: `scripts/update_hosts.sh` passes `dependencies = NA` for fresh; `data-raw/cypher_prep.sh` and `data-raw/worker_prep.sh` leave pak's default, which is hard dependencies.

The rewritten `NEWS.md` bullet, changed after round 1, holds: its sentence about the workflow matches the failed run, and its last sentence matches the solve.

Private text: searched the added lines for home paths, host names and local environment files, and checked that the repositories named are public. None found.

The `link-tests` run on commit d53302c9, whose `DESCRIPTION` has the tag, passed the dependency step and the step that installs each fresh. Its tests were still running when this was written, so their result is not part of this review.
