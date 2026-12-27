## Checklist read

- `code-check-infra.md`: in full.
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (table rows and evidence blocks skipped), plus "Documentation Staleness" and "Credentials". The other H3s not read.
- `code-check-r.md`: by heading: "A `data-raw/` script must load the source tree, not the installed package", "Tests that silently do not run", "A `skip_if_not()` skips only its own `test_that()` block", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "A `function(...)` mock hides arguments the real callee no longer accepts". The rest not read.
- `code-check-shell.md`: "Quoting", "A verification command can be shadowed by a shell function or alias". The rest not read.
- `code-check-spatial.md`: no heading names a shape this diff uses.

index, diff and changed files read from file

## Enumeration

Set: every sentence or instruction step that `git diff 8d41069f...HEAD` wrote or changed outside `planning/`, `man/` and `NAMESPACE` (rows 1-68), plus the copies elsewhere of a changed fact (rows 69-76). 76 members. F1-F7 point at Findings.

Measured with: `docker compose config` on copies of `docker/` (Compose 2.15.1, and 2.33.0 in a throwaway container), throwaway containers (one Engine older than 28.0.0, Docker Desktop for Mac), `psql` URI parsing against a closed port, the branch installed into a scratch library, and link's tags and `origin/main`. Nothing was measured on a Linux host.

| # | Where | Sentence or step (short) | Population | How checked | Verdict |
|---|---|---|---|---|---|
| 1 | NEWS.md:3 | published on 127.0.0.1, only this machine (older Engine excepted) | databases `docker/` starts, default settings | renders: unset and empty `FRESH_DB_BIND` | holds; an override entry is row 7 |
| 2 | NEWS.md:3 | was published on every interface with a login in the file | the same, before | old port line | holds for the default both halves describe |
| 3 | NEWS.md:3 | `FRESH_DB_BIND` names another address, `0.0.0.0` opens it | bind values | renders | holds |
| 4 | NEWS.md:3 | four things; old container keeps its port | existing containers | counted; port is fixed at create | holds |
| 5 | NEWS.md:3 | address in `FRESH_DB_PORT` is refused: update, bare port, then `up` | readers with an address | renders; read as an order of steps | refusal holds; order fails (F3) |
| 6 | NEWS.md:3 | `up` / `run --rm loader` recreates on the settings' image and directory; check first | existing containers | port line changed; defaults read | holds |
| 7 | NEWS.md:3 | override `ports:` is added beside; same port stops the start: remove it | every override entry, every Compose | renders on 2.15.1 and 2.33.0 | fails (F1) |
| 8 | NEWS.md:3 | README "Ports" has the steps, repeat per instance | instances | read README | holds |
| 9 | NEWS.md:4 | the two functions are removed | the two | NAMESPACE, grep | holds |
| 10 | NEWS.md:4 | a script that calls either stops with "could not find function" | bare, `::`, `:::` calls | ran all forms | fails (F5) |
| 11 | NEWS.md:4 | use `frs_habitat()` | former callers | export exists | holds |
| 12 | NEWS.md:4 | not drop-in: other inputs, connectivity checks, one long table | former callers of both | `frs_habitat()` body | holds |
| 13 | NEWS.md:4 | `frs_habitat_access()` unchanged | that function | diff hunks | holds |
| 14 | NEWS.md:5 | breaking for link v0.56.0 to v0.115.0; internal gone, export holds the code | every release in the range | all 189 link tags: takers run v0.56.0 to v0.115.0, none in range without | holds |
| 15 | NEWS.md:5 | those releases stop without it: use v0.115.1 or later | the same; v0.115.1 to v0.117.0 | tags grep | holds |
| 16 | NEWS.md:5 | the export gives the answers it gave | every input | body moved as it was | holds |
| 17 | NEWS.md:5 | the two other internals stay | the two | grep `R/` | holds |
| 18 | docker/README.md:96 | published on 127.0.0.1 port 5432, only this machine | default | render | holds |
| 19 | :96 | `FRESH_DB_PORT` another port, bare; `FRESH_DB_BIND` another address | both variables | renders | holds |
| 20 | :96 | `0.0.0.0` opens every IPv4 interface and, Desktop for Mac, IPv6 | Linux, Desktop for Mac | listener on Desktop is dual-stack; Linux not measured | holds as far as measured |
| 21 | :96 | set either in shell or `docker/.env` | both | renders | holds |
| 22 | :96 | Engine older than 28.0.0 exception | older engines | accepted | not re-checked |
| 23 | :98 | change the login first; it is in a public file | every opener | compose file | holds |
| 24 | :98 | `POSTGRES_PASSWORD` read only on an empty directory: use `ALTER ROLE` | existing databases | image behaviour, compose | holds |
| 25 | :98 | give `PGPASSWORD` and `DATABASE_URL` the same value | every password | `psql` URI parse; render with `$` | fails (F6) |
| 26 | :98 | the loader prints `DATABASE_URL` | loader | load.sh:73 | holds |
| 27 | :98 | put values in the override, `environment:` for `db` and `loader` | first instance | auto-merge; gitignored | holds except `$` (F6) |
| 28 | :98 | a second instance leaving that file out puts them in one it names | second instances | compose file-list rule | holds |
| 29 | :100 | add no override `ports:`, remove one | every reader | render | holds as an instruction |
| 30 | :100 | Compose adds it beside rather than replacing | every override form, every Compose | renders on both versions | fails for `!override` (F1) |
| 31 | :100 | same port, no address: stops the start | the same | render; start measured on one Engine older than 28.0.0 only | fails for `!override` (F1) |
| 32 | :100 | another port, no address: publishes everywhere | plain entries | render | holds |
| 33 | :100 | use the two variables; `config` shows the entries | all | renders | holds |
| 34 | :102 | a container keeps the port it was created with; `start` does not change it | existing containers | port fixed at create | holds |
| 35 | :102 | published as before until recreated, everywhere unless the variable held an address | containers made before | old port line | holds; an override that replaced the list is the unstated second exception, erring to caution |
| 36 | :102 | from the starting checkout, nothing running on it | readers with a container | A second checkout | holds |
| 37 | :104 | bring the checkout up to date | all | n/a | holds |
| 38 | :105 | address in `FRESH_DB_PORT`: bare port or drop it | `.env` or shell; 5432 and other ports | render with it unset | "drop it" fails off 5432 (F2) |
| 39 | :105 | Compose refuses the file for every command | every command, with and without a project name | ran each on 2.15.1 | fails (F4) |
| 40 | :105 | keep this order | readers with an address | old port line | holds |
| 41 | :106 | run `config`, read `ports:`, `image:`, `source:` | with or without `.env`, override | renders | holds |
| 42 | :106 | one entry, on 127.0.0.1 or the bind address; remove an adding override | every override | renders: a `!override` entry shows no address, so the test catches it | holds |
| 43 | :106-112 | image and directory must match what the two `inspect` commands print | first instance | ran both on Docker Desktop, one mount; Linux not measured | holds as far as measured |
| 44 | :113 | unset image is the default, moving an older database | databases with no `FRESH_DB_IMAGE` | compose default, git history | holds |
| 45 | :113 | image differs: set it as "Image" says | released older defaults | "Image" names the released one; in a second-instance shell the export must change instead, since it outranks `.env` | holds with that note |
| 46 | :113 | directory differs: wrong checkout or `FRESH_DB_DATA` missing | checkouts | compose volume line | holds |
| 47 | :114 | `up -d db` recreates on what step 3 showed | existing containers | config change; where the old address and new default render alike nothing needs recreating | holds |
| 48 | :114 | `run --rm loader` would too | the same | `depends_on` | holds |
| 49 | :116 | steps act on one instance; repeat with its exports and name, or remove | every other instance | A second instance | holds |
| 50 | :118 | remote users then need `FRESH_DB_BIND`, after the login | other machines | render; grep found no host-gateway user | holds |
| 51 | :140 | image and bind are exported because `.env` reaches every project and only an export outranks it | second instances | Compose precedence | holds |
| 52 | :146, :156 | export and unset lines carry `FRESH_DB_BIND` | second instances | read | holds |
| 53 | compose:22-24 | published on 127.0.0.1; older Engine exception | default | render | holds |
| 54 | compose:24-25 | `FRESH_DB_BIND`; `0.0.0.0` opens it | bind values | render | holds |
| 55 | compose:25-28 | login public, change it; existing database takes `ALTER ROLE` | all | read | holds |
| 56 | compose:28-31 | loader variables take the same value, in the override | every password | as rows 25, 27 | fails (F6) |
| 57 | compose:36 | example line with `FRESH_DB_BIND=127.0.0.1` | second instance | render | holds |
| 58 | CLAUDE.md:28 | check internals link takes by `getFromNamespace()`: tests several, `R/` none since v0.115.1 | link tests and releases | grep of v0.115.1 to v0.117.0 and `origin/main` | holds |
| 59 | CLAUDE.md:28 | link calls the three exports where it took internals; which internals stay and why | three exports, three internals | link `R/`, knowledge `origin/main`, test-utils.R | holds |
| 60 | CLAUDE.md:28 | knowledge takes `.frs_run_connectivity()` too, pins no version | knowledge | knowledge DESCRIPTION and code, formals test | holds |
| 61 | CLAUDE.md:372 | waterbody tables come from one helper in every reader | the three named | grep of callers | holds |
| 62 | README.md:94 | wrapper list without the two names | the six listed | NAMESPACE | holds |
| 63 | predicates.R:323-324 | the helper's text is that of `lake_rear` and `wetland_rear` | both predicates | code | holds |
| 64 | utils.R:2659-2660, :2720 | unlisted or missing group is `"cw"`, such as a custom network's `NA`; `@param` link | export and classify | ran the export; read `.frs_group_required()` | true of the export; the custom-network example misleads (F7) |
| 65 | link_tests.R:16-22, :112 | when `compare` fails, what a re-run drops, what is only listed; the message | compare paths | `compare_runs()` | holds |
| 66 | link-tests.yaml:4-17 | not a flows caller; two checkouts; fails on a regression; no database | workflow runs | workflow and script | holds |
| 67 | helper-test_names.R:38-41 | what the name scan does not flag (reflow) | live tests | diff only removes tests | holds |
| 68 | test-frs_habitat.R (section, name, two comments), test-link_exports.R (header, three comments), test-utils.R (two names) | what each test covers and why | the tests named | read bodies, link call sites, knowledge call | holds |
| 69 | docker/README.md:56, :86 | `localhost:5432` for QGIS and R | local clients | libpq tries each address of `localhost` | holds |
| 70 | compose:17-20 | connect-from-R example | local clients | the same | holds |
| 71 | docker/README.md "Restart after stop" | just `up -d db` | containers made before | covered by "Ports" and "Image" | holds |
| 72 | load.sh:268 | hint naming `FRESH_DB_PORT` | bare ports | read | holds |
| 73 | tuning.md, data-raw `second.yml` | overrides carry no `ports:` | tracked override examples | grep | holds |
| 74 | CLAUDE.md "`FRESH_PG*`" | defaults to the container at `localhost` | tests | as row 69 | holds |
| 75 | R/, tests, man, vignettes, research | no live reference to the removed names | tracked files outside history | `git grep` | holds |
| 76 | NEWS.md older entries, data-raw logs | name the removed functions | history | read | holds as history |

## Findings

- **[severity: security]** F1. docker/README.md:100 (and NEWS.md:3, fourth point): "Compose adds it beside the one here rather than replacing it" and "one with no address on the same port now stops the container from starting" are false for an entry tagged `!override`. On Compose 2.33.0, `ports: !override ["5432:5432"]` renders one entry with no `host_ip`: it replaces the loopback entry, the container has nothing to collide with, and the database is published on every interface with the public login. A reader who sees it start would conclude they have no such entry. On 2.15.1 the tag is ignored and both sentences hold. The instruction to remove an override entry, and step 3's "one port entry, on 127.0.0.1", still catch it.
  **Rule:** code-check-infra.md "Compose `!reset` discards the value written after it, so a service can silently lose its volume" (it tells authors to write `!override` to replace a list)
- **[severity: fragile]** F2. docker/README.md:105: "make it a bare port or drop it". Dropping `127.0.0.1:5433` moves the database to 5432. Step 3 passes (one entry on 127.0.0.1, same image and directory), then step 4 recreates it on the wrong port: it collides with whatever holds 5432, such as the first instance, or its clients on 5433 stop connecting. Dropping is safe only when the port was 5432.
  **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** F3. NEWS.md:3, second point: it ends "then run `docker compose up -d db`", and only the later points say to check the image, the data directory and override entries before an `up`. A reader with an address in `FRESH_DB_PORT` who acts in order recreates the container before those checks, which for a database built on the old image with no `FRESH_DB_IMAGE` moves it to the default image.
  **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** F4. docker/README.md:105: "Compose refuses the file until you do, for every command" is false. With an address in `FRESH_DB_PORT` and `COMPOSE_PROJECT_NAME` exported (the second-instance shell) or `-p`, `ps`, `logs`, `images` and `top` run (2.15.1). `config` is refused. It errs toward caution.
  **Rule:** none
- **[severity: fragile]** F5. NEWS.md:4: "A script that calls either stops with "could not find function"" is false for a namespaced call: `fresh::frs_habitat_species()` says `'frs_habitat_species' is not an exported object from 'namespace:fresh'`. Only the bare call gives the quoted message. Low.
  **Rule:** none
- **[severity: fragile]** F6. docker/README.md:98 and docker/docker-compose.yml:28-31: "give the loader's `PGPASSWORD` and `DATABASE_URL` the same value" fails for some passwords. In `DATABASE_URL`, a `@`, `/` or `%` written as it is breaks the URI (measured with `psql`: wrong host, bad port, invalid percent-encoded token). In the override's `environment:`, Compose interpolates `$`: `Pa$word` renders as `Pa` with a warning, so a new data directory is initialised with another password than the one typed, and the loader fails against one set by `ALTER ROLE`.
  **Rule:** code-check.md "Credentials"
- **[severity: fragile]** F7. R/utils.R:2659-2660 (and man/frs_habitat_models.Rd): "such as the `NA` a row of a custom network carries". The export does answer `"cw"` for `NA`, but the doc introduces it as the lookup `frs_habitat_classify()` makes, and classify refuses any row with a NULL `watershed_group_code` (#308), telling a network with no groups to set a constant. A reader would leave the group `NA` and be refused. Low: the failure is loud.
  **Rule:** code-check.md "Documentation Staleness"
