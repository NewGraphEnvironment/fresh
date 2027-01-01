Sys.unsetenv("PGSERVICE"); Sys.setenv(PGHOST="localhost",PGPORT="5432",PGDATABASE="fwapg",PGUSER="postgres",PGPASSWORD="postgres",PGOPTIONS="-c statement_timeout=100000")
pkgload::load_all(".",quiet=TRUE); source("tests/testthat/helper-db.R")
ex<-paste(readLines("man/frs_barriers_minimal.Rd"),collapse="\n"); ex<-sub("(?s).*\\\\dontrun\\{\n","",ex,perl=TRUE); ex<-sub("(?s)\nDBI::dbDisconnect\\(conn\\).*","",ex,perl=TRUE)
r<-frs_test_tbl("ex435_raw"); m<-frs_test_tbl("ex435_min"); st<-frs_test_tbl("ex435_st"); ex<-gsub("working.barriers_raw",r,ex,fixed=TRUE); ex<-gsub("working.barriers_minimal",m,ex,fixed=TRUE); ex<-gsub("\\\\%","%",ex); 
# finder reads a group's streams, the rest of the example as written
ex<-sub('table     = "whse_basemapping.fwa_stream_networks_sp"',sprintf('table = "%s"',st),ex,fixed=TRUE)
c0<-frs_db_conn(); DBI::dbExecute(c0,sprintf("create table %s as select * from whse_basemapping.fwa_stream_networks_sp where watershed_group_code='UFRA' and blue_line_key in (select blue_line_key from whse_basemapping.fwa_stream_networks_sp where watershed_group_code='UFRA' group by 1 order by count(*) desc limit 400)",st))
eval(parse(text=ex))
q<-function(s)DBI::dbGetQuery(conn,s)
print(q(sprintf("select count(*) n, count(localcode_ltree) coded, count(*) filter (where exists (select 1 from whse_basemapping.fwa_stream_networks_sp s where s.blue_line_key=b.blue_line_key and b.downstream_route_measure>=s.downstream_route_measure and b.downstream_route_measure<s.upstream_route_measure and s.localcode_ltree=b.localcode_ltree)) right_code from %s b",r)))
for(t in c(r,m,st))DBI::dbExecute(conn,paste("drop table if exists",t))
