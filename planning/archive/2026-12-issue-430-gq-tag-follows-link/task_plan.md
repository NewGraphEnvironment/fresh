# Task: link-tests cannot install: link pins gq at a tag and fresh does not (#430)

`link-tests` installs link's dependencies and fresh's in one step. link asks for
`NewGraphEnvironment/gq@v0.25.2` in `Remotes:` since its v0.126.0, and fresh's `DESCRIPTION`
asks for `NewGraphEnvironment/gq` with no tag. pak takes one reference per package and refuses
the two, so every fresh pull request fails before a test starts.

## Decided at the gate

- **Settle it in fresh, with link's tag** (the owner, 2026-12-30, in the issue body): fresh's
  `gq` entry becomes `NewGraphEnvironment/gq@v0.25.2`, and the two tags move together from
  then on. Dropping link's tag, and resolving `gq` apart in the workflow, are not taken.
- **No new check for the pair of tags** (mechanism, this session): pak's own error names the
  package and both references (`findings.md`), so a second check would say the same thing. A
  comment at the install step says what to do about it.
- **The order when the tag moves: link first, fresh next** (mechanism, this session). The
  check installs link's default branch, so a fresh pull request with a newer tag fails until
  link's default branch has it. The cost: from the moment link's tag moves until fresh's
  follows, `link-tests` fails on every fresh pull request, as it does now.
- **A patch release with one NEWS bullet** (mechanism, this session, changed by the review):
  `DESCRIPTION` ships in the package, so this is not a change that releases nothing. The bullet
  says "No code change", as 0.68.0's does.

## Phase 1: Give fresh's gq entry link's tag

- [x] Read link's `Remotes:` on its default branch again. If its `gq` tag is no longer
      `v0.25.2`, use the tag it has now and say so in the pull request.
- [x] `DESCRIPTION`: `NewGraphEnvironment/gq` becomes `NewGraphEnvironment/gq@v0.25.2`.
- [x] Compare the two `Remotes:` fields for any other package both name. Read on 2026-12-30:
      fresh names `gq` alone, so `gq` is the only one in common.
- [x] Resolve the workflow's package list with pak from the two `DESCRIPTION` files, before
      and after the edit: the first must refuse and the second must solve with `gq` at the tag.

## Phase 2: Write down that the two tags move together

- [x] `.github/workflows/link-tests.yaml`: a comment at the dependency step. fresh's `gq` tag
      is link's; on a conflict over `gq`, copy the tag link's default branch has.
- [x] `CLAUDE.md`, above the conventions marker, in the paragraph on link: one sentence with
      the same rule and the order (link first, fresh next).
- [x] File an issue in link's repository asking for one line beside its own `gq` entry's
      notes: when that tag moves, fresh's follows. Search its open issues first.
- [x] `NEWS.md`: one bullet under a development heading, starting "No code change": what an
      install with suggested packages now gets, and that `gq`'s tag follows link's.

## Phase 3: The check passes on the pull request

This plan is archived before the pull request opens, so these two boxes stay open here. Their
results are in the pull request.

- [ ] Open the pull request with `Bump: patch`. `link-tests` passes on it, and its log has both
      a `base: N tests` and a `PR: N tests` line: the compare step can pass with no base
      results, so a green job is not enough. The last run that passed had 1894 on each.
- [ ] R-CMD-check and pkgdown pass: the two vignettes that use `gq` build at v0.25.2.

## Owed at the end (reported, done after merge)

- [ ] Start a new `link-tests` run on PR #429 by bringing main into its branch; a re-run of the
      old one keeps the untagged `DESCRIPTION`. It merges once that passes.

## Validation

- [ ] Tests pass
- [x] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

How each change is proved: Phase 1 by the pak solve before and after; Phase 3 by the
`link-tests` run on the pull request itself, whose compare step must list both runs. No R code
changes, so link's outputs cannot move. On this one pull request the base's `DESCRIPTION` still
has no tag. That step installs hard dependencies only, and `gq` is not one, so it cannot
conflict there.
