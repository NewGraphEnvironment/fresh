**If we do it:** `docker compose run --rm loader --bcfishobs` loads fish observations again, and the fwapg gate tests each behaviour on its own, so a database is reported current for exactly what it has. **If we never do:** stage 4 fails after stages 1-3, and the gated tests keep reading a half-current database as wholly stale.

This is move 12 of `planning/backlog.md` (#338). Run `/planning-init <this issue>`: its batches are the scope, one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 12, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` reads it as unplaced, and folds it into a move other than this one.

## Batch 13: Local database build checks

**Why here:** One scratch fwapg built from `docker/` with `--bcfishobs` verifies the loader and runs the gate under `FRESH_FWAPG_CURRENT=true`. The scratch build is a second instance set up exactly as `docker/README.md`'s "A second instance" does, with every variable that section exports (its own compose project and image among them). Without its own project, compose would recreate the existing database's container from the changed values, and without the image an older pin in `docker/.env` would build it on the old image.

**Touches:** `docker/load.sh`, `docker/README.md`, `tests/testthat/test-frs_fwapg_gate.R`, `tests/testthat/helper-db.R`, `tests/testthat/test-frs_migration_trial.R`, a new `data-raw/logs/bcfishobs_load_334/`, `CLAUDE.md`

**To decide at the gate:**

- #336: key each gated test on its own behaviour; point `CLAUDE.md`'s trial example at the rework's branch; or carry the rework onto the fwapg branch the loader builds (work in the fwapg fork).
- #334: call `process.sh` and stop it before the parquet dump and the S3 ACL call; or repeat its two load steps in fresh's loader, which cannot publish by accident.

In flight elsewhere: fwapg's follow-up for the `fwa_indexpoint()` rework is open (search `repo:NewGraphEnvironment/fwapg is:open indexpoint`). Waits on no move: it shares only `CLAUDE.md` with moves 5, 8, 10 and 14, and whichever merges second brings `main` in.

| issue | title |
|---|---|
| #334 | docker/load.sh --bcfishobs runs make all, and bcfishobs has no Makefile |
| #336 | fwapg gate: a newgraph-built fwapg has the watershed fix but not the head-case measure, and the gate treats them as one |




