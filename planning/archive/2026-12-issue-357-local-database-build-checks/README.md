## Outcome

Backlog move 12: the loader's fish observations (#334) and the fwapg gate (#336). `docker/load.sh --bcfishobs` works again: it repeats bcfishobs's two load steps itself, because the script that wraps them goes on to publish. `--bcfishobs-only` adds or replaces the observations in a loaded database, an unknown argument is refused, and a half-built schema is refused with the statements that clear it. The gate has one key per fwapg fix, so a `newgraph` build, which has one of the two, runs that fix's test and says what is missing for the other. No file under `R/` or `inst/` changes. Split off: #390, for the vignette and examples that read a view bcfishobs no longer fills. Found on the way and drafted on our fork: bcfishobs settles ties in no fixed order (NewGraphEnvironment/bcfishobs#3).

## Measurement

- Full load on an empty directory: 3 h 15 min, 375,959 observations against 375,962 in the older local database. Stage 4 alone: 14 min and 13 min.
- 99.3% of shared observations sit where the older database has them. Two runs on one source agree no better (99.4%), so the difference is bcfishobs's ties and not the loader: `research/bcfishobs_observations.md`.
- Gate: eight states over two databases, all as planned. `drop_exbc` alone ends the watershed error the test pins, and the rework alone ends that and gives the head case. This corrected #336 and `research/fwa_point_snap.md`, which had each misstated what `drop_exbc` does.
- Full suite, branch against main: 965 shared tests on each database. None differ on the older one; on the new build one does, the watershed test, which main skips and the branch passes.
- `/code-check branch`: 4 rounds, 3, 4, 3 and 5 findings, ended on an enumeration of 190 facts and guards. No finding in rounds 2 and 4 was a fault in shipped code.
- Wrong turns kept in `findings.md`: missing keys were read as the province renumbering its records, from comparing two source tables; comparing the observations disproved it. The watershed key was first described as covering the whole error, and a second source of it, which only the rework ends, turned up in round 3 (`second_source.txt`).

## Evidence

`data-raw/logs/bcfishobs_load_334/`: `full*`, `again*` and `after_drops*` are the three runs; `compare*`, `gate_states.txt`, `suites.txt`, `refusals.txt` and `second_source.txt` the results.

Closed by: the pull request for branch 357-backlog-move-12-local-database-build-che
