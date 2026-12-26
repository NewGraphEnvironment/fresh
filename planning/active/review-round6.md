# Code-check round 6: the round 5 fix commit (ae9d5383)

## Checklist read

- `code-check-infra.md`: in full.
- Headings of the other code-check files. No R, shell or spatial rule names a shape this commit uses; `code-check.md` "Documentation Staleness" and "Credentials" apply.

## Enumeration

Set: every sentence or instruction step ae9d5383 wrote or changed outside `planning/`, counted once where NEWS, README, the compose comment or roxygen/Rd repeat it. 21 members.

Measured with `docker compose config` on a copy of `docker/` (Compose 2.15.1, and 5.8.1 in a throwaway container, its image removed afterwards) and `psql` URI parsing against a closed port. No database was touched. Nothing was measured on a Linux host.

| # | Where | Sentence or step (short) | Population | How checked | Verdict |
|---|---|---|---|---|---|
| 1 | NEWS | now published on 127.0.0.1; was on every interface with a login in the file | default settings, before and after | render; old port line | holds |
| 2 | NEWS | `FRESH_DB_BIND` names another address, `0.0.0.0` opens it; change the login first, on an older Engine anyway | bind values, every Engine | render; accepted Engine exception | holds |
| 3 | NEWS | with an older database, read README "Ports" before the next `up` or `run` | readers with a database | README steps below | holds |
| 4 | NEWS | its container keeps the old port until recreated | existing containers | port is fixed at create | holds |
| 5 | NEWS | an address in `FRESH_DB_PORT` is refused | five address forms, `docker/.env` or shell, both Compose versions | renders: every one refused | holds |
| 6 | NEWS | the recreate takes the image and data directory the settings give | existing containers | render with none, `.env` and exports | holds |
| 7 | NEWS | a script that calls either removed function stops with an error | bare, `::`, `:::` | neither name is exported or defined | holds |
| 8 | `R/utils.R`, Rd | an unlisted group is `"cw"`, and so is a missing code | every `wsg_codes` value | function body (`incomparables = NA`, then `"cw"`); Rd matches | holds |
| 9 | README | use letters and digits for the password | every password | renders; YAML caveat: an unquoted map value of digits with a leading zero is read as octal, not a realistic choice | holds |
| 10 | README | Compose reads a `$` in an override's value | override values | `Pa$word` renders `Pa`, with a warning | holds |
| 11 | README | `@`, `/` or `%` break `DATABASE_URL` | the three characters | `psql`: wrong host, bad port, invalid token | holds |
| 12 | README | add no override `ports:` entry, remove one | every override form | renders: add, replace (`!override` on 5.8.1) | holds |
| 13 | README | use the two variables | port and address | renders | holds |
| 14 | README | `docker compose config` shows the port entries | both versions | renders | holds |
| 15 | README step 2 | an address in `.env` or the shell: cut it to the port number | 5432 and other ports | render of the bare port | holds |
| 16 | README step 2 | Compose refuses the file until then | `config`, `up`, `run` | renders; some read-only commands with a project name still run, which errs toward caution | holds |
| 17 | README step 3 | one port entry, on 127.0.0.1 or the bind address | every override | renders: an added or address-less entry fails the test | holds |
| 18 | README step 3 | publishing the port clients use | port set in `.env`, shell, override, or only in the starting shell | renders | holds |
| 19 | README step 3 | remove the `ports:` from an override that adds or changes one | plain and `!override` | renders: after removal a changed port reads 5432, which row 18 rejects, and the variable restores it | holds |
| 20 | compose comment | loader variables take the same value, of letters and digits | every password | rows 9-11 | holds |
| 21 | compose comment | put them in the override, `environment:` for `db` and `loader` (reflow) | first instance | list-form override renders in all three places | holds |

### F1 to F7

| Finding | Answered | Did cutting text remove something needed |
|---|---|---|
| F1 `!override` | yes: both "added beside" sentences are gone from README and NEWS, no copy elsewhere | no: "remove one that is there" and step 3's one-entry test remain, and catch every form rendered |
| F2 "drop it" | yes | no |
| F3 NEWS order | yes: NEWS gives no steps; README checks (step 3) before `up` (step 4) | no: the default-image warning is in step 3, the override advice under "Ports" |
| F4 "for every command" | yes | no |
| F5 error message | yes | no |
| F6 password characters | yes, README and compose comment | no |
| F7 custom-network `NA` | yes, `R/utils.R` and Rd | no |

An upgrading reader who follows NEWS, then README "Ports" top to bottom, reaches no step that opens the port or moves the database without a check that shows it first.

### The four steps, as written

| Case | What `config` shows after steps 1 and 2 | Outcome |
|---|---|---|
| no `docker/.env` | one entry, 127.0.0.1:5432, default image, this checkout's `postgres-data` | step 3 compares image and directory before `up`; a port or image given only in the starting shell shows as a mismatch |
| `FRESH_DB_PORT=127.0.0.1:5432` | refused until cut to 5432; then 127.0.0.1:5432 | correct; the old container was already on loopback, so `up` has a change to make only if the image or directory settings changed |
| `FRESH_DB_PORT=127.0.0.1:5433` | refused until cut to 5433; then 127.0.0.1:5433 | correct |
| override with a `ports:` entry | 2.15.1: two entries. 5.8.1: two, or one replaced under `!override` | every form is removed by step 3 or the bold paragraph; a non-default port then goes in `FRESH_DB_PORT`, which "publishing the port your clients use" asks for |
| second instance, its exports set | one entry, 127.0.0.1:5433, exported image and `postgres-data-2`, even with the first instance's `.env` naming another image and `0.0.0.0` | correct; an address left in the exported port is refused, as step 2 says |

## Clean
