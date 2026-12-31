## Checklist read

- `code-check-infra.md`: in full.
- `code-check-python.md`: in full.
- `code-check.md`: A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice; Documentation Staleness; An assertion that matches an interpolated value cannot see the claim around it. 23 not read.
- `code-check-r.md`: A `data-raw/` script must load the source tree; `on.exit()` at a script's top level never fires; Verify a float-formatting fix in its consumer; Postgres row order is never fixed; `sprintf("%g", x)` writes `Inf` and `NA` into SQL; Rscript reads a script as it runs; A database driver's value is not a base R type; A value compared as `::text`. 134 not read; lines over 500 characters in the eight were cut there.
- `code-check-spatial.md`: FWA `upstream_route_measure` misses the next segment's start; FWA main flow is not edge type 1000 alone; FWA lookup area follows watershed codes; A relation between FWA watershed codes is not a place; A name is not a key. 98 not read; long lines cut the same way.
- `code-check-shell.md`: none read (79 headings); the diff holds no shell code.

index, diff and changed files read from file.

## Findings

- **[severity: bug]** research/fwa_upstream_predicate.md:160-163: "`.frs_stream_guards()` drops both kinds of row only where a query adds it, and `frs_network()` and its siblings add it for FWA's own stream network, not for a table of your own." This is false for one sibling. `frs_waterbody_network()` (R/frs_waterbody_network.R, exported) is one by the file's own caller table ("upstream, prune and waterbody siblings"). It traverses `whse_basemapping.fwa_stream_networks_sp` with the 4-argument `fwa_upstream()` / `fwa_downstream()` and adds no guard at all.
  - Measured read-only: `frs_waterbody_network(con, 356517488, 1)`, a placeholder origin, returns 13,906 lakes in 47 watershed groups. All 13,906 waterbody keys are on placeholder segments.
  - It matters only from a placeholder origin: the 4-argument form from a real-coded origin returns neither kind of row. But a fixture or caller built on the sentence would expect the guard there.
  - `frs_network()`, its waterbody branch, `frs_network_upstream()`, `frs_network_downstream()` and `frs_network_prune()` also skip the guard under `include_all = TRUE`.
  - This is in the passage an earlier round rewrote (which queries drop the rows).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/fwa_upstream_predicate.md:114-117 ("Test fixtures"): "Live tests on real segments do [hold pairs they answer differently], one way only (TRUE in the longer form, NULL in the 4-argument one, for a second segment with no local code)". The forms also differ on those tables as FALSE (longer) against NULL (4-argument), with the missing local code on either segment. The probe evidently compared `coalesce(x, false)` (planning/active/task_plan.md, Phase 2), and the sentence drops that.
  - Measured on unbroken FWA rows, all ordered cross-blue-line pairs, in the AOI most live tests use (`wscode_ltree <@ '100.190442.999098.995997.058910.432966'`; 189 rows, 1 with no local code):
    - TRUE / NULL: 13 pairs (second segment has no local code).
    - FALSE / NULL: 4 pairs (first segment has none).
    - FALSE / NULL: 3 pairs (second segment has none).
  - `frs_habitat()`'s extract adds no stream guard, so its tables hold that row.
  - The file's own "Missing and placeholder codes" tables give these FALSE-against-NULL cells. The two answers differ under negation (`NOT FALSE` is TRUE, `NOT NULL` is NULL).
  - The same wording is in planning/active/findings.md:88 ("Every differing pair ... is TRUE in the measure form, NULL in the 4-argument one").
  - "Differ on whether the answer is TRUE" would be true. The conclusion that no test rests on it is not affected.
  - This is in the section an earlier round rewrote (the Test fixtures text).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked and holding

- The saved bodies match `pg_get_functiondef` for all six installed definitions.
- The truth tables match the bodies and the logs, and the quoted counts match `counts.tsv`.
- The caller table matches the calls under `R/`.
- No two blue lines share both codes in the sub-basin AOIs the live `frs_habitat()` and `frs_cluster()` tests use, so "none is the case the old sentence got wrong" holds for them. Whole ADMS does hold such pairs.
- A check of the added lines for private text (home paths, host names, addresses and ports, private repository names) found nothing beyond a generic local default.
