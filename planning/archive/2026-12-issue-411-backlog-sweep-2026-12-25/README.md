## Outcome

Backlog sweep of 2026-12-25, run as planned work. All 16 open issues of its frozen set are placed; two had no place before it. Move 18 is open: the link release it waited on is out (link v0.115.1), and it now carries three batches under a new umbrella, #412. They are the internals link used to call (#387), the older one-species habitat path (#407) and the docker database on loopback (#409). No issue was closed, and move 13 and the #265 single were read and still wait.

The review was three rounds over prose, the second and third clean. Its one finding: batch 21 was written from the one consumer #387 names, link, and not from a search for consumers. `knw_compare_rules()` in NewGraphEnvironment/knowledge takes `.frs_near_river_specs()` too, so folding that internal into its export would have broken it with every "Done when" met. The batch, #412 and #387 now keep the internal until that caller uses the export, filed as NewGraphEnvironment/knowledge#531. Before retiring an internal, search the organisation for its name.

`backlog_edits.patch` and `umbrella_18.md` are as drafted before the review, with `#9901` standing in for #412; `planning/backlog.md` and #412's body are current.

## Measurement

Read on 2026-12-25:

- link's list of fresh internals: three at v0.115.0, none at v0.115.1, v0.115.3 and v0.116.0. This ended move 18's wait.
- The port entry #409 proposes, rendered with `docker compose config` (Compose 2.15.1): loopback by default and with a bare port, every interface with `FRESH_DB_BIND=0.0.0.0`, and refused with an address in `FRESH_DB_PORT`. So batch 25 gives an order: update the checkout, then the value, then `up`.
- Batch 24's removal made on a scratch copy, related tests run with no database: 860 expectations, 0 failures, 108 tests skipped. The live tests did not run.

Closed by: the pull request for branch 411-backlog-sweep-2026-12-25
