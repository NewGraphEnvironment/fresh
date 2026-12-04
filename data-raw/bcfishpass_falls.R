# Fetch barrier falls from bcfishpass
#
# Source: bcfishpass.falls_vw (materialized from CABD waterfalls + FISS obstacles)
# Canonical repo: https://github.com/smnorris/bcfishpass
#
# Needs a connection with the bcfishpass schema. frs_db_conn() reads the
# standard PG* env vars: point them at a database that has it, or pass
# args explicitly.
#
# Falls data is stable — re-run when bcfishpass refreshes CABD data.

conn <- fresh::frs_db_conn()

falls <- DBI::dbGetQuery(conn,
  "SELECT blue_line_key,
          downstream_route_measure,
          watershed_group_code,
          falls_name,
          height_m,
          barrier_ind
   FROM bcfishpass.falls_vw
   WHERE barrier_ind = TRUE"
)

DBI::dbDisconnect(conn)

write.csv(falls, "inst/extdata/falls.csv", row.names = FALSE, na = "")

cat("Saved inst/extdata/falls.csv\n")
cat("  Barrier falls:", nrow(falls), "\n")
cat("  Watershed groups:", length(unique(falls$watershed_group_code)), "\n")
