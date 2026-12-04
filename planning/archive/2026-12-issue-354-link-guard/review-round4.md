# Code-check round 4: link-tests dependency install (`git diff 39397710..HEAD -- .github`)

## Checklist read

- `code-check-infra.md`: in full.
- `code-check-r.md`, by heading: "pak Behavior", "Reproducibility", "Two repos pinning the same remote at different tags is an unsolvable install", "`pak` refuses to install a package that needs no compiler", "`load_all()` refuses an installed dependency below the `Imports:` floor, so measure old-against-new from a frozen worktree". Not read: the remaining headings (about 125), none of which names a tool or shape this diff uses.
- `code-check-shell.md`, by heading: "An Actions `run:` step with no `shell:` has no `pipefail`", "`a && b || c` runs `c` when any step before the `||` fails". Not read: the remaining headings (about 85).
- `code-check-spatial.md`: no heading read (the diff touches no spatial tool); all headings unread.
- `code-check.md`: the prose of every H3 under `## Mechanisms` that applies here ("A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "A fix lands in one of two callers that share a harness", "Restore the bug and prove the guard fires", "A shared working tree, and what generators leave in it"), table rows skipped. The remaining Mechanisms H3s and the stand-alone rules were not read.

## Clean

No issues found.

## What was checked, and how

Answers to the brief's questions, each from the code or the CI log, not from documentation alone.

1. **Where `remotes::install_deps()` installs.** remotes 2.5.0 (`remotes:::safe_install_packages`) calls `utils::install.packages()` with no `lib`, so it writes to `.libPaths()[1]`. In that step no `R_LIBS` is set, and the step's env in run 47349037451 shows `R_LIBS_USER: /home/runner/work/_temp/Library`, the library setup-r-dependencies' pak installed into. pak itself lives in a separate library (`R_LIB_FOR_PAK`), which is not on the run steps' paths. So install_deps writes into the same shared library as pak, never into `lib-base` or `lib-pr`.

2. **Can it give the two runs different versions of a shared dependency?** No. It runs once, before both runs, into the one shared library, and both runs read that library after their own `lib-*`. `upgrade = "never"` returns only `UNINSTALLED` rows (`remotes:::upgradable_packages`), so it never changes a package pak installed. A package it does install (one only the base needs) is visible to both runs. The only per-run difference left is the `lib-*` holding fresh.

3. **Can `upgrade = "never"` leave the base below a version floor?** remotes compares the installed version with the repo's, not with DESCRIPTION's floor, so it would leave an installed package below a floor the base declares. That fails loudly, not silently: `R CMD INSTALL fresh-base` load-tests the package, and `loadNamespace()` enforces Imports floors from DESCRIPTION. Reaching it also needs the PR to have lowered a floor the base set, while pak installs the current Posit binaries. A failed `install.packages()` inside install_deps only warns (`R_REMOTES_NO_ERRORS_FROM_WARNINGS` defaults to true), so Rscript exits 0, but the missing Imports then fails `R CMD INSTALL` under `bash -eo pipefail`. Loud both ways.

4. **Can install_deps pull fresh in after the remove line?** Not through fresh's DESCRIPTION. `dependencies = NA` resolves to Depends, Imports and LinkingTo (`standardise_dep(NA)`). `combine_remote_deps()` drops `Remotes:` entries not in that set, so `NewGraphEnvironment/gq` (Suggests) is not touched. fresh's Imports (cli, DBI, RPostgres, sf, withr, yaml) are CRAN packages that do not depend on fresh. If something did install fresh into the shared library, `lib-*` comes first on the run's paths and would shadow it. The order (remove, install_deps, the two `R CMD INSTALL`s) is still sequential in one `bash -e` step, so the remove precedes every fresh install. In the green run, install_deps printed nothing (nothing to install) and each run loaded fresh 0.60.0 from its own `lib-*`, before and after.

5. **Is `any::remotes` needed and sufficient?** It is sufficient: pak installs it into the shared library, where the bare Rscript finds it. It may also come in through devtools' dependencies, but listing it states the dependency the step actually uses.

## Where the two-sides mechanism reaches in this diff

Round 3's mechanism: every check compares two sides and assumes they differ only in the thing under test. Each place this diff reaches:

- **Base run vs PR run, shared dependencies.** Both read one library, installed once before either run, so they share every non-fresh package and version. Holds.
- **Base's own declared environment vs what the base run gets.** This is the one place the sides are not each package's own environment. The base run sees the PR's resolution plus the base's missing hard dependencies, not the base's Suggests: `install_deps(dependencies = NA)` skips Suggests, whereas the refused `deps::../fresh-base` under `dependencies = "all"` would have added them. That matters only when a PR drops a Suggests package and link's database-free tests reach fresh code that needs it. Today fresh's only `requireNamespace()` on a Suggests package is mirai in `frs_habitat()` (`R/frs_habitat.R:419`, `workers > 1`), a database path the runner never reaches, and link's tests name none of fresh's Suggests. So this is noted, not reported.
- **A floor the base sets above the PR's.** It is not met silently. It fails `R CMD INSTALL fresh-base`, as in point 3.
- **A fresh in the shared library vs in `lib-*`.** It would be shadowed, not loaded. `find.package()` returns the first match, so `link_tests.R`'s `length(fpath) == 1L` cannot see a shadowed copy. That is harmless for which fresh loads, and it is code from before this diff.
- **The re-run of regression files.** It runs against `lib-pr` and the same shared library, so the diff does not change it.

index, diff and changed files read from file
