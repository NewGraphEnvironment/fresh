# Review round 3: #430

## Checklist read

- `code-check-infra.md`: in full.
- `code-check-python.md`: in full.
- `code-check-r.md`: "pak Behavior", "Reproducibility", "Two repos pinning the same remote at different tags is an unsolvable install" (to its policy bullets), "`pak` refuses to install a package that needs no compiler"; every other heading not read (138 of 142, by round 1's count of the file).
- `code-check-shell.md`: "An Actions `run:` step with no `shell:` has no `pipefail`"; every other heading not read (78 of 79, by the same count).
- `code-check-spatial.md`: no heading names anything in this diff; none read.
- `code-check.md`: the prose of the 14 mechanisms, with table rows and evidence blocks skipped and very long paragraphs cut at 500 to 600 characters; the opening of "A wrapper's exit is not the work" was read in part. Also "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it", "Secrets in Committed Files", "Firewall Defaults", "Credentials", "Gitleaks pre-commit hook". The other headings not read.

index, diff and changed files read from file

## Clean

No issues found.

## The mechanism behind round 1's finding, and where it reaches

A result measured on one route (the dependencies of two local `DESCRIPTION` files) was written as a claim about every route (any install of the two packages). Each sentence in the four edited files that says what an install does:

| Sentence | Route it names | Checked by | Holds |
|---|---|---|---|
| NEWS: the workflow stopped because pak refused the two references | the workflow | the failed run's log names both references at the dependency step | yes |
| NEWS: an install of fresh with its suggested packages gets that release of gq | fresh from GitHub | solved this branch from GitHub, suggested packages included: `gq` 0.25.2 | yes |
| CLAUDE.md: both packages' dependencies in one step | the workflow | one step, link's checkout plus `deps::../fresh-pr` | yes |
| CLAUDE.md: until fresh's follows, it fails on every pull request at the install step | the workflow | the same solve with `main`'s untagged entry is refused; with the tag it solves, 190 packages | yes, bar the pull request that brings the tag, which "until" covers |
| Workflow comment: pak takes one ref per `Remotes:` package | one solve | the same pair of solves | yes |
| Workflow comment: on a conflict, copy link's tag | the workflow, whichever side is ahead | link ahead or fresh ahead, the tags match afterwards | yes |

## Numbers and populations

- `v0.25.2`: a `gq` tag; link's `Remotes:` on its default branch (v0.127.0) reads it, and so does this branch's `DESCRIPTION`.
- "two vignettes": `gq::` calls are in `fwa-network-query.Rmd` and `subbasin-query.Rmd`, and in no other tracked text file.
- "link's first": link's installs do not read fresh's `gq` entry. link from GitHub with its suggested packages solves, fresh at its v0.62.0 pin and `gq` at 0.25.2, though that fresh names `gq` with no tag.
- Packages both name in `Remotes:`: fresh names `gq` alone.
- The later install of the base's dependencies: 26 packages, no `gq`.
- 1894 tests, 0 failing, 317 skipped on each side: read in the last passing run's log.
- The workflow file parses, and the step's `with:` values are unchanged.
- Private text: searched the added lines for home paths, host names and private repository names; none found.

The `link-tests` run on commit `d53302c9` had passed both install steps and was running link's tests when this was written.
