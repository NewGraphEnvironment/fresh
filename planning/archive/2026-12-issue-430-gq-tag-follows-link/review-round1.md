# Review round 1: #430

## Checklist read

- `code-check-infra.md`: in full.
- `code-check-python.md`: in full.
- `code-check-r.md`: "pak Behavior", "Reproducibility", "Two repos pinning the same remote at different tags is an unsolvable install", "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared"; 138 of 142 not read.
- `code-check-shell.md`: "An Actions `run:` step with no `shell:` has no `pipefail`", "`a && b || c` runs `c` when any step before the `||` fails", "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "A failed `git fetch` leaves the comparison you make next reading stale refs", "A failed `cd` lets every later command run in the directory you were already in"; the opening of "`gh` CLI" only; 73 of 79 not read.
- `code-check-spatial.md`: no heading names anything in this diff; 103 of 103 not read.
- `code-check.md`: the prose of all 14 mechanisms, evidence blocks and table rows skipped, and "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it", "Secrets in Committed Files", "Gitleaks pre-commit hook"; 21 of 39 not read.

index, diff and changed files read from file

## Findings

- **[severity: bug]** NEWS.md:3 — "fresh and link can again be installed together with their suggested packages" is false for an install from GitHub, before and after this change. link's `Remotes:` also pins fresh itself, at `@v0.62.0`, so pak refuses any other fresh reference beside link, whatever fresh's `gq` entry says. A reader who acts on the sentence gets a refused install.

  Solved with pak 0.11.1, suggested packages included unless noted, link at v0.127.0:

  | Asked for | Result |
  |---|---|
  | link and this branch of fresh, both from GitHub | refused: `fresh@v0.62.0` conflicts with `fresh@<branch>` |
  | link from a checkout, this branch of fresh from GitHub | refused, same conflict |
  | link and fresh `main` from GitHub, hard dependencies only | refused: `fresh@v0.62.0` conflicts with `fresh` |
  | link v0.125.0 (no tag on `gq`) and fresh `main` from GitHub | refused, same conflict, so "again" is wrong there too |
  | link and `fresh@v0.62.0`, the release link pins | refused on `gq`; that release's entry has no tag and this change cannot reach it |
  | link and fresh, both from local `DESCRIPTION` files (`local::`) | solved, 155 packages |
  | their dependencies only (`deps::`), as the workflow asks | solved; refused with fresh `main`'s untagged entry |

  The last two rows are what the change fixes. The sentence holds if it names that case: the dependencies of a checkout of each, suggested packages included, resolve together again.
  - **Rule:** code-check-r.md "Two repos pinning the same remote at different tags is an unsolvable install" ; code-check.md "A guard's scope, escape hatches, and remedies"

## Checked and correct

- `v0.25.2` in `DESCRIPTION` and NEWS: link's `Remotes:` on its default branch reads `gq@v0.25.2` (v0.127.0).
- "installs both packages' dependencies in one step": one `setup-r-dependencies` step, `working-directory: link-base` plus `deps::../fresh-pr`.
- "the workflow reads link's default branch": the link checkout has no `ref:`; the second is pinned to the first's sha.
- "fails on every pull request at the install step": the failed run stopped at that step, on the two `gq` references. A pull request that brings fresh's tag level is the one that ends it.
- "pak takes one ref per `Remotes:` package too": the solve is refused with the untagged entry and passes with the tag.
- The later `remotes::install_deps()` step on the base: 26 packages, no `gq`.
- "two vignettes use for map colours": `gq` is called in `fwa-network-query.Rmd` and `subbasin-query.Rmd` and in no other vignette, nor in `R/` or `tests/`.
- Workflow file: still parses, and the step's `with:` values are unchanged.
- Planning notes: 156, 190 and 131 packages, 1894 tests with 0 failing and 317 skipped on each side, the run times, link's release time, the pin's commit subject and the `gq` v0.25.2 to v0.26.0 file list all reproduce. link's install scripts were not checked.
- Private text: searched for home paths and private repository names; none found.

The `link-tests` run on this branch was still installing when this was written, so its result is not part of this review.
