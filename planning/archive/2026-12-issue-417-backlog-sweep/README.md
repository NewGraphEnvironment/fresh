## Outcome

Backlog sweep of 2026-12-27, run as planned work. All 15 open issues of its frozen set are placed; two had no place before it. Move 20 (#415, the docker README's example and its schema list) is free to start. Move 21 (#414, the near-river internal folded into its export) waits on NewGraphEnvironment/knowledge#531. No issue was closed, and move 13 and the #265 single were read and still wait. The bodies of #414, #415 and NewGraphEnvironment/knowledge#531 say the same as the file.

The review was three rounds, the second and third clean. Both findings of the first were one shape: a sentence wider than the measurement behind it. Batch 26's check named no species and let the builder pick any ADMS fall, when only two of the seven falls, and only for species with a 25 % access limit, can tell a working example from a broken one. Try an acceptance check against the data before writing it into a batch.

`backlog_edits.py`, run on the file as it stood at a66f3cfc, gives this pass's `planning/backlog.md`.

## Measurement

Read on 2026-12-27:

- `frs_*()` calls whose named arguments were set against the function's formals: 1,916, with one bad argument, `falls` in `docker/README.md`. Left out: `planning/`, `research/`, `inst/issues/`, `NEWS.md` and logs.
- Steepest 100 m below each ADMS fall in `inst/extdata/falls.csv`, on the fall's own blue line. Only the two under 25 % suit batch 26's check, and it now names them:

| blue line | fall at (m) | steepest below |
|---|---:|---:|
| 356333292 | 2,115 | 16.4 % |
| 356242028 | 1,707 | 23.6 % |
| 356352514 | 14,154 | 32 % |
| 356263300 | 2,618 | 32 % |
| 356333200 | 3,515 | 45 % |
| 356359826 | 398 | 46 % |
| 356360448 | 4,692 | 72 % |

- link takes the near-river internal at each release from v0.67.0 to v0.115.0, and each of those also takes the internal fresh 0.67.0 removed, so folding it stops no further link release.

Closed by: the pull request for branch 417-backlog-sweep-2026-12-27
