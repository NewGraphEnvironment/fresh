# Findings — link-tests cannot install: link pins gq at a tag and fresh does not (#430)

## Issue context

**If we do it:** the `link-tests` check runs again. **If we never do:** it fails on every fresh pull request before a test starts, so no pull request is checked against link.

## Problem

`link-tests` installs link's dependencies and fresh's in one step. link v0.126.0 (on its default branch since 2026-12-30 00:09 UTC) asks for `NewGraphEnvironment/gq@v0.25.2` in `Remotes:`. fresh's `DESCRIPTION` asks for `NewGraphEnvironment/gq` with no tag. pak takes one reference per package and refuses the two:

```
Could not solve package dependencies:
* NewGraphEnvironment/gq@v0.25.2: NewGraphEnvironment/gq@v0.25.2 conflicts with NewGraphEnvironment/gq, to be installed
```

Both test runs are then left without results, and the compare step ends with `neither run produced results`.

First seen on PR #429, which changes only `planning/`: https://github.com/NewGraphEnvironment/fresh/actions/runs/52698177170. The last run that passed was on 2026-12-29 at 04:51 UTC, when link's default branch had no tag on `gq`. fresh's own R-CMD-check and pkgdown runs are not affected.

## Proposed

- [ ] Decide where it is settled. Give fresh's `gq` entry the same tag, which then moves in both repos together; or drop the tag in link; or have the workflow resolve fresh's `gq` apart from link's, since `gq` is only in fresh's `Suggests`.
- [ ] Check every other package both repos name in `Remotes:` for the same mismatch.
- [ ] `link-tests` passes on a pull request, with results from both runs.

## Decisions

- **2026-12-30:** settle it in fresh. fresh's `gq` entry in `Remotes:` takes the tag link's has, `v0.25.2`, and the two tags move together from then on. The other two options above are not taken. PR #429 (planning only) merges once `link-tests` passes on it.


## Measured on 2026-12-30

Each solve is `pak::pkg_deps(..., dependencies = "all")` with pak 0.11.1 on a Mac, from the
two `DESCRIPTION` files alone (link at v0.127.0, fresh at v0.68.0). The workflow runs on Linux.

| What was solved | fresh's `gq` entry | Result |
|---|---|---|
| link and fresh | no tag | refused: `gq@v0.25.2 conflicts with NewGraphEnvironment/gq` |
| link and fresh | `@v0.25.2` | solved, 156 packages |
| link and fresh, with devtools, testthat and remotes, as the workflow asks | `@v0.25.2` | solved, 190 packages, `gq` 0.25.2 |
| fresh alone, with rcmdcheck and pkgdown | `@v0.25.2` | solved, 131 packages, `gq` 0.25.2 |

- The failed run's log on PR #429 carries the same refusal and names both references.
- `gq` is the only package fresh names in `Remotes:`, so no other package can differ.
- `gq` v0.26.0 is out. Between v0.25.2 and it, two QML style files, their index and two QML
  functions changed. The registry and the two functions fresh's vignettes call
  (`gq_reg_main()`, `gq_tmap_style()`) are not among the changed files.
- A package that depends on fresh does not take on fresh's `gq` tag, because pak follows only
  hard dependencies past the first level and `gq` is in fresh's `Suggests`. The solves above
  show it: link also depends on a package that suggests `gq` with no tag in its `Remotes:`,
  and they solve.
- link's install scripts install fresh with hard dependencies only, so they do not read the tag.
- link's pin came in as "Install crate and gq at a release tag".
- A pull request's re-run uses the merge commit of its first run, so PR #429 needs a new run,
  not a re-run, to see the tag. Bringing main into its branch starts one. Closing and reopening
  it should too; that was not tried.
- The workflow's later step, `remotes::install_deps()` on the base's fresh, takes hard
  dependencies only: `remotes::dev_package_deps(".", dependencies = NA)` on the untagged
  checkout lists 26 packages and no `gq`.
- The last `link-tests` run that passed reports 1894 tests, 0 failing, 317 skipped, on each side.
