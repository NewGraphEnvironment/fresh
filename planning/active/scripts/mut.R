# builds with one step left out; each must fail a named test
m<-commandArgs(TRUE)[1]; Sys.setenv(PGHOST="127.0.0.1",PGPORT="55435",PGDATABASE="fwapg",PGUSER="postgres",PGPASSWORD="postgres",NOT_CRAN="true")
d<-file.path(tempdir(),"pkg");dir.create(d);file.copy(c("DESCRIPTION","NAMESPACE","R","tests","inst"),d,recursive=TRUE); f<-file.path(d,"R/frs_barriers_minimal.R"); s<-paste(readLines(f),collapse="\n")
E<-list("none"=NULL,
 "no measure rule"=c("        AND (b.blue_line_key <> a.blue_line_key\n             OR b.downstream_route_measure < a.downstream_route_measure)",""),
 "kept by any, not only by a kept row"=c("    tbl_left, tbl_kept, below)\n\n  repeat","    tbl_left, tbl_left, below)\n\n  repeat"),
 "drops a ring"=c("          !isTRUE(.frs_db_execute(conn, sql_keep_first) > 0)) break","          TRUE) break"),
 "ends when nothing was dropped"=c("    .frs_db_execute(conn, sql_settle)\n","    if (!isTRUE(.frs_db_execute(conn, sql_settle) > .n_kept)) break\n"))
e<-E[[m]]; if(m=="ends when nothing was dropped"){ # settle also removes the kept rows, so count them
 s<-sub("    if (!isTRUE(.frs_db_execute(conn, sql_keep_free) > 0) &&\n          !isTRUE(.frs_db_execute(conn, sql_keep_first) > 0)) break","    .n_kept <- .frs_db_execute(conn, sql_keep_free)\n    if (!isTRUE(.n_kept > 0)) .n_kept <- .frs_db_execute(conn, sql_keep_first)\n    if (!isTRUE(.n_kept > 0)) break",s,fixed=TRUE);stopifnot(grepl(".n_kept",s,fixed=TRUE))}
if(length(e)){stopifnot(grepl(e[1],s,fixed=TRUE)); s<-sub(e[1],e[2],s,fixed=TRUE)}; writeLines(s,f)
suppressMessages(pkgload::load_all(d,quiet=TRUE)); r<-as.data.frame(testthat::test_file(file.path(d,"tests/testthat/test-frs_barriers_minimal.R"),reporter="silent",package="fresh"))
b<-r$test[r$failed>0|r$error]; cat(sprintf("%s: %d tests fail\n%s",m,length(b),paste0("   - ",b,"\n",collapse="")))
