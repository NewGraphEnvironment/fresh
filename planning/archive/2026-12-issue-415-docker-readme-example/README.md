## Outcome

The "Connect from R" example in `docker/README.md` now runs: it passes the falls as a break source, loads `fresh` first, says which tables it leaves in the `working` schema, and says to use your own port. The two places that list what a loaded database shows now name only what the loader creates; `bcfishpass_ref`, `cabd` and `fresh` are gone from them. QGIS gets its own list, of spatial tables, since a schema that was created need not show anything there. `working.crossings` is loaded and not mentioned in the README, and was left so.

## Measurement

Taken on 2026-12-27 on a local database built by an older loader, against fresh 0.67.0 from this branch, with the falls table in a scratch schema.

- The old block stopped with `could not find function "frs_habitat"`, and with `library(fresh)` first, with `unused argument (falls = "working.falls")`.
- The new block, on ADMS: 47,029 segments and 235,145 habitat rows for 5 species. A second run gave the same counts and no duplicate `(id_segment, species_code)`.
- Bull trout above the falls on blue lines 356242028 (1707 m) and 356333292 (2115 m) read not accessible with the label, and accessible without it; below each fall, accessible.
- Schema names listed in the README and created by no loader source: three before (`bcfishpass_ref`, `cabd`, `fresh`), none after. These were read from the sources, not from a fresh load.

Closed by: the pull request for branch 415-docker-readme-example-calls-frs-habitat
