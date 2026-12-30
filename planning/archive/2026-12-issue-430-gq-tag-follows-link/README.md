# link-tests installs again: fresh's gq entry carries link's tag (#430)

## Outcome

`link-tests` stopped at its install step on every pull request, because link's `Remotes:` asked
for `gq` at v0.25.2 and fresh's named no release, and pak takes one reference per package. fresh's
entry now carries the same tag, as the owner decided. The workflow and `CLAUDE.md` say that the
two tags move together, link's first, because the workflow reads link's default branch. A
matching reminder is filed in link's repository. What was learned: the tag only makes the two
packages' dependencies resolve together from checkouts. Installing both from GitHub is still
refused, because link also pins fresh itself, and an early NEWS sentence said otherwise.

## Measurement

| Solved with pak 0.11.1, link at v0.127.0 | fresh's `gq` entry | Result |
|---|---|---|
| the workflow's package list | no tag | refused, naming both `gq` references |
| the workflow's package list | `@v0.25.2` | 190 packages, `gq` 0.25.2 |
| fresh alone, with rcmdcheck and pkgdown | `@v0.25.2` | 131 packages, `gq` 0.25.2 |

A run of `link-tests` on this branch passed the install step on the Linux runner, and R-CMD-check
passed with `gq` at the tag. The results of link's tests are on the pull request.

`gq` is the only package fresh names in `Remotes:`, so no other package can differ from link's.

## Evidence

- The run that failed: Actions run 52698177170, on PR #429.
- The run on this branch: Actions run 52790012179.

## Owed

- [ ] Start a new `link-tests` run on PR #429 by bringing main into its branch; a re-run of the
      old one keeps the untagged `DESCRIPTION`. It merges once that passes.

Closed by: the pull request for branch 430-link-tests-cannot-install-link-pins-gq-a
