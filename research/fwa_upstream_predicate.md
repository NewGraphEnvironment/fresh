# `FWA_Upstream()`: what each form compares

**Verified:** 2026-12-31; the confluence step and the section on one line 2027-01-01 · **Issues:** #242, #423, #428, #435, #438, #439 · **Produced by:** `data-raw/fwa_upstream_checks_423.R`, which reads the installed definitions and writes the truth tables and the network counts to `data-raw/logs/fwa_upstream_423/` (a local fwapg, PostgreSQL 17.5); the section on one line by `data-raw/barriers_minimal_435.R`, to `data-raw/logs/barriers_minimal_435/`; the link build and the lines of two rivers by `data-raw/cluster_confluence_link_428.R`, to `data-raw/logs/cluster_confluence_428/` · **Status:** read from the function bodies and measured; the confluence step is left out on a one-label watershed code since 0.68.3 (#428); on a longer code it runs whether or not any stream carries the parent code (#438).

`FWA_Upstream(a, b)` asks whether `b` is upstream of `a`. fresh calls two forms,
and they answer differently. Below, a segment is written `wscode` / `localcode`,
and its codes **differ** when both are there and are not equal.

The rules below are the function bodies' and hold for any codes. The tables, and
the consequences drawn from the rules, take each local code to be the segment's
watershed code or under it. 569 rows of the network have a local code that is
not, and for those a table or a consequence can fail: 172 of them are upstream of
themselves in the 8-argument form.

| form | arguments | called by |
|---|---|---|
| 4 | the two codes of each segment | the confluence step of `frs_cluster()`, the access check in `frs_habitat_classify()`, `frs_classify(breaks = )`, `frs_network()` and its upstream, prune and waterbody siblings, `frs_aggregate()`, `frs_feature_index()`, and in `frs_habitat_connect()` the distance filter and the connected-waterbody step |
| 8 or 10 | blue line, measure and the two codes of each; optionally `include_equivalents` and `tolerance` | `frs_cluster()` upstream or both (so `frs_habitat()` and `frs_habitat_connect()`), `frs_barriers_minimal()`, `frs_network_features(direction = "upstream")` |

The 8-argument call reaches the 10-argument function by its two defaults
(`include_equivalents = false`, `tolerance = 0.001`), and that one calls an
11-argument function with its one measure given twice. The rule is in the
11-argument body.

## The 4-argument form reads codes alone, and admits equality

Where `a`'s codes are equal, `b` is upstream when both of its codes sit under
them. `<@` is descendant **or equal**, so the same codes are upstream of each
other.

Where `a`'s codes differ, `b`'s watershed code must be under `a`'s, and then
either:

- **tributary:** `b`'s watershed code sorts above `a`'s local code and is not under
  it, and `b`'s local code is under `a`'s watershed code and sorts above `a`'s
  local code; or
- **same watershed code:** `b`'s local code is at least `a`'s.

| `a` | `b` | result |
|---|---|---|
| `100` / `100` | `100` / `100` | TRUE |
| `100` / `100` | `100.300000` / `100.300000` | TRUE |
| `100` / `100` | `200` / `200` | FALSE |
| `100` / `100.200000` | `100` / `100.200000` | TRUE |
| `100` / `100.200000` | `100.300000` / `100.300000` | TRUE |
| `100` / `100.200000` | `100.200000` / `100.200000` | FALSE |
| `100` / `100.200000` | `100.100000` / `100.100000` | FALSE |

**For a fixture:** segments built with `localcode_ltree = wscode_ltree` on one
watershed code are all upstream of each other, wherever they sit. A segment that
must be excluded by this form needs a code that is not a descendant.

The form reads no measure, so two segments with the same codes are not ordered by
it. So `.frs_distance_filter()` handles one blue line by measure and asks `FWA_Upstream()`
only across blue lines.

## The longer form adds measures, and its own rules across blue lines

`b`'s watershed code must be under `a`'s. Then, with `include_equivalents = false`:

- **`a`'s codes equal:** `b` is on another blue line, or on the same one at
  `a`'s measure plus `tolerance` or above. A segment on another blue line with
  **both** codes equal to `a`'s is left out (the body's comment: "exclude
  distributaries with equivalent codes and different blkeys"). So is one on
  another blue line with `a`'s watershed code and no local code.
- **`a`'s codes differ**, any one of:
  - the same blue line, at `a`'s measure plus `tolerance` or above;
  - a tributary: `b`'s watershed code sorts above `a`'s local code and is not
    under it (`b`'s local code is not read);
  - the same watershed code with a strictly larger local code. This reads no
    blue line, so it also admits a segment **below** on `a`'s own line.

| `a` (blue line 1 at 1,000 m) | `b` | result |
|---|---|---|
| `100` / `100` | itself | FALSE |
| `100` / `100` | line 1 at 2,000 m | TRUE |
| `100` / `100` | line 1 at 0 m | FALSE |
| `100` / `100` | line 2, `100` / `100` | FALSE |
| `100` / `100.200000` | line 2, `100` / `100.200000` | FALSE |
| `100` / `100` | line 2, `100` / `100.200000` | TRUE |
| `100` / `100.200000` | line 2, `100` / `100.300000` | TRUE |
| `100` / `100.200000` | line 1 at 500 m, `100` / `100.300000` | TRUE |
| `100` / `100` | line 1 at 500 m, `100` / `100.300000` | FALSE |
| `100` / `100.200000` | tributary `100.300000` | TRUE |
| `100` / `100.200000` | tributary `100.200000`, `100.100000` or `100.200000.500000` | FALSE |

So across blue lines this is **not** the 4-argument rule. Two differences to watch
in a fixture: two lines carrying one pair of codes are mutually upstream in the
4-argument form and neither is upstream in the longer one; and where `a`'s codes
differ, the same watershed code needs a strictly larger local code here and an
equal one will do there.

A tributary counts as upstream of a mainstem position **below its own mouth**,
whenever the mainstem row has `localcode = wscode`: `a` at 0 m on blue line 1,
`100` / `100`, has `100.300000` upstream of it.

### On one line the codes can contradict the measures

The last two tests of the differing-codes rule ask neither which line `b` is on
nor, on `a`'s own line, which measure is higher. Two kinds of line are caught:

- **the local code falls going upstream:** `100` / `100.3` at 100 m and `100` /
  `100.2` at 500 m are each upstream of the other, one by the measures and one
  by the codes;
- **the local code sorts below the line's own watershed code and is not an
  ancestor of it,** `100.5` / `100.2`: any two positions on it, and on two such
  lines of one watershed code, are each upstream of the other.

On the network, 3,681 pairs of neighbouring segments on 1,695 lines have the
lower one counted upstream of the higher. On 1,528 of those lines every such
pair has ordinary codes, each local code being the watershed code or under it,
so a search for odd codes does not find them (`falling.tsv`).

**So where two positions can be on one line, take the answer there only where the
measures agree with it,** and where the answer removes something, remove it only
for a row that stays.
`frs_barriers_minimal()` does both (#435): on one line a barrier counts as
downstream only at a lower measure, only a kept barrier removes another, and
where every barrier left has another below it, the first is kept and the pass
goes on. Before that it deleted every row with another downstream, in one
statement, and two such barriers deleted each other. In link's two province-wide
builds of 2027-01-01 that left 7,197 barriers with no kept one at or below them
(counted per species), and 57 places in 19 watershed groups without a cut.
`fwa_downstream()` has the same trait, and the access walk does not guard
against it (#439; `research/fwa_downstream_walk.md`).

### `include_equivalents` and `tolerance`

Only the same-blue-line test changes. Against `a` at 1,000 m, `tolerance` 1:

| `b`'s measure | `false` (needs `a + tolerance` or above) | `true` (above `a`, or within `tolerance` of it) |
|---|---|---|
| 998 | FALSE | FALSE |
| 999.5, 1000, 1000.5 | FALSE | TRUE |
| 1001, 1002 | TRUE | TRUE |

`include_equivalents` does not lift the exclusion of another line carrying the
same codes. With `tolerance = 0` a segment with both codes is upstream of itself.
`frs_barriers_minimal()` passes 1 m by default, not the function's 0.001, and
`frs_network_features()` passes 1 m.

With the default `tolerance`, a single segment carrying both a cluster label and
its connect label is not upstream of itself, which is what makes `frs_cluster(direction = "both")`'s on-spawning protection observable.

### Test fixtures

No test relied on the sentence this file used to carry, that the longer form
falls back to the 4-argument rule across blue lines. The suite was run
(2026-12-31) with a probe at each function above that writes the longer form,
comparing the two on every pair of rows on different blue lines in the tables
each call read; calls inside parallel workers, which run on real segments, were
not seen. Every pair it saw that one form calls upstream and the other does not
was on real segments (TRUE in the longer form, for a second segment with no local
code), and the tests there assert nothing that rests on it. The upstream walks in
the `frs_network_features()` tests read whole networks and were not compared; they
assert that two result modes agree, or only that ids come back.

## Missing and placeholder codes

A row with no local code (328,961 in the network) or a placeholder `999.*`
watershed code (208,189) is **not** kept out by these functions in every case.
"Line" is a blue line. Upstream, `b` is the candidate above `a`; downstream, the
candidate below it.

`b` has no local code, `a` has both:

| `b` is on | upstream, 4 | upstream, 8 | downstream, 4 | downstream, 8 |
|---|---|---|---|---|
| `a`'s line | NULL | TRUE | NULL | TRUE |
| another line, same watershed code | NULL | FALSE | NULL | NULL |
| a tributary above `a` (upstream) or the stream `a` is a tributary of (downstream) | NULL | TRUE | NULL | NULL |

`a` has no local code, `b` has both:

| `b` is on | upstream, 4 | upstream, 8 | downstream, 4 | downstream, 8 |
|---|---|---|---|---|
| `a`'s line | NULL | FALSE | NULL | TRUE |
| another line, same watershed code | NULL | FALSE | NULL | NULL |
| a tributary above `a` (upstream) or the stream `a` is a tributary of (downstream) | NULL | FALSE | TRUE where `b`'s codes are equal, else NULL | TRUE where `b`'s codes are equal, else NULL |

Where the longer form answers TRUE with a local code missing, the test that
passed did not read the missing one: it compared measures on one blue line, or a
tributary's watershed code with the stream below it. `research/fwa_downstream_walk.md` has what this does to a downstream
walk.

Every placeholder row carries one watershed code, and its local code is that code
or none; no blue line holds both placeholder and other rows. So a real-coded `a`
never has a placeholder upstream or downstream of it, in either form, and the
reverse. Between placeholder rows:

| `b` is on | upstream, 4 | upstream, 8 | downstream, 4 | downstream, 8 |
|---|---|---|---|---|
| `a`'s line (above, or below for downstream) | TRUE | TRUE | FALSE | TRUE |
| another placeholder line | TRUE | FALSE | FALSE | FALSE |

That table is for rows with the local code.

## The confluence step of `frs_cluster()`

Where a cluster's lowest segment starts within `confluence_m` of its line's mouth,
the upstream check also tries the parent stream, `subpath(wscode, 0, -1)`. A
one-label code has no parent: that expression is the empty ltree, and every ltree
descends from it. So the step is tried only where the code has more than one
label (#428, since 0.68.3). `.frs_cluster_up_pred()` writes:

```sql
FWA_Upstream(
  cm.blue_line_key, cm.downstream_route_measure,
  cm.wscode_ltree, cm.localcode_ltree,
  st.blue_line_key, st.downstream_route_measure,
  st.wscode_ltree, st.localcode_ltree
)
OR (
  cm.downstream_route_measure < <confluence_m>
  AND nlevel(cm.wscode_ltree) > 1
  AND FWA_Upstream(
    subpath(cm.wscode_ltree, 0, -1), cm.wscode_ltree,
    st.wscode_ltree, st.localcode_ltree
  )
)
```

The second call is the 4-argument form with `a` = (the parent's watershed code, the
cluster's watershed code), whose codes differ: a spawning row counts where it is
above the cluster's stream on the parent, or on a tributary that joins the parent
above it.

Whether any stream carries the parent's code is not checked. Where none does, as
with the `920` of `920.388982`, a stretch of coast, the second call counts spawning
on another river under that code whose codes sort above the cluster's. #438 has
the counts, and whether to leave the step out there too.

Without the `nlevel` line a one-label code gives `a` = (empty, the cluster's
watershed code). Everything is under an empty code, so what is left is the
tributary test: the spawning row's watershed code sorts above the cluster's and is
not under it, **and its local code sorts above the cluster's code**. That is
another river, or a placeholder row, and never the cluster's own river, whose
codes are under the cluster's. So the guard takes away nothing on the cluster's own
river. What the first call does not find there (a cluster with no local code, or
spawning on another line with the same two codes), the second did not find either.

| cluster | spawning on | result (`confluence_m` 10) | through 0.68.2 (no longer in the log) |
|---|---|---|---|
| `100` / `100` at 0 m | `900.100000` / `900.100000`, another river | FALSE | TRUE |
| `100` / `100` at 1,000 m | the same | FALSE | FALSE |
| `100.300000` / `100.300000` at 0 m | the same | FALSE | FALSE |
| `100` / `100` at 0 m | `900.100000`, no local code | FALSE | NULL |
| `200` / `200` at 0 m | `100.300000` / `100.300000` | FALSE | FALSE |
| `100` / `100` at 0 m | a placeholder row with its local code | FALSE | TRUE |
| `100` / `100` at 0 m | `100.500000` / `100.500000`, its own tributary | TRUE | TRUE |
| `100.300000` / `100.300000` at 0 m | `100.500000` / `100.500000`, a tributary of its parent | TRUE | TRUE |
| `900.100000` / `900.100000` at 0 m | `900.200000` / `900.200000`, another river under a parent code no stream carries | TRUE (#438) | TRUE |

**Real data has the case.** 3,754 segments in 35 watershed groups have a
one-label watershed code and start within 10 m of their mouth; 3,456 of them are
connectors (`edge_type` 1450), 3,751 are off the main line, and 2,327 have no
local code. In 7 of the 35 groups (BARR, CHWK, FRCN, INKR, KISP, LFRA, LSKE)
another river's code sorts above, with a local code that does too. In the other
28 only placeholder rows sort above, 14 of them with the local code the statement
needs. These count segments that pass the measure test, not clusters reached:
a segment matters only where it is a cluster's lowest.

**What the guard changes in a link build:** nothing in the one group measured. In
LFRA on link's `default` and `bcfishpass` bundles (2027-01-01, link 0.129.3), four
clusters each of bull trout, chinook, coho and steelhead have their lowest segment
at a mouth on a one-label code. The unguarded step is TRUE for all of them, and so
is the first call, so none rests on the step, and every habitat flag is the same
with and without the guard (`data-raw/cluster_confluence_link_428.R`,
`data-raw/logs/cluster_confluence_428/`).

**One cluster on two rivers** could lose a real connection to the guard, since only
its lowest segment is tested. It needs stream lines of two rivers within 1 m, the
distance segments are clustered at. Six of the seven groups have none. LSKE has one
such place: a connector on `910.784071`, the group's only segment of that river,
meets a side stream of the Skeena (`rivers_pairs.csv`).

bcfishpass's queries for bull trout, chinook, coho, steelhead and westslope
cutthroat run the step on every watershed code, each reading spawning in one
watershed group; its sockeye query has no such step.

On a side line whose code has several labels, the step tries the river's parent,
not the line the side line joins.
