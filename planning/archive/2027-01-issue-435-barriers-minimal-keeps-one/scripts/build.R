# one build of one group: args <arm b|a> <WSG> <config> <link tree>
a<-commandArgs(TRUE); arm<-a[1]; g<-a[2]; config<-a[3]; stopifnot(arm%in%c("b","a"))
suppressPackageStartupMessages({pkgload::load_all(a[4],quiet=TRUE);library(DBI)})
stopifnot(identical(exists(".frs_barriers_reduce",asNamespace("fresh")),arm=="a")) # the arm's own fresh
tag<-if(config=="default")"d"else"m"; P<-sprintf("bm435_%s%s_%s",arm,tag,tolower(g)); W<-sprintf("w435_%s%s_%s",arm,tag,tolower(g)); src<-paste0("fresh_",config)
conn<-lnk_db_conn(dbname="fwapg",host="localhost",port=5432L,user="postgres",password="postgres"); x<-function(...) dbExecute(conn,sprintf(...))
x("set statement_timeout='20min'"); cfg<-lnk_config(config); cfg$pipeline$schema<-P; loaded<-lnk_load_overrides(cfg)
stopifnot(dbGetQuery(conn,sprintf("select count(*) n from pg_namespace where nspname in ('%s','%s')",P,W))$n==0)
lnk_persist_init(conn,cfg,species=cfg$species)
# the barriers of other groups that this group's walks can reach: on its lines, or on a code above it
for(t in c("barriers","barrier_overrides")) { cols<-paste(dbGetQuery(conn,sprintf("select column_name c from information_schema.columns where table_schema='%s' and table_name='%s' order by ordinal_position",P,t))$c,collapse=",")
 reach<-sprintf("blue_line_key = any(array(select distinct blue_line_key from whse_basemapping.fwa_stream_networks_sp where watershed_group_code='%1$s'))",g)
 codes<-sprintf("array(select distinct subpath(w,0,k) from (select distinct wscode_ltree w from whse_basemapping.fwa_stream_networks_sp where watershed_group_code='%s' and wscode_ltree is not null) f, generate_series(1,nlevel(w)) k)",g)
 n<-if(t=="barriers") x("insert into %1$s.barriers (%2$s) select %2$s from %3$s.barriers where watershed_group_code<>'%4$s' and (%5$s or wscode_ltree = any(%6$s))",P,cols,src,g,reach,codes) else
   x("insert into %1$s.barrier_overrides (%2$s) select %2$s from %3$s.barrier_overrides o where watershed_group_code<>'%4$s' and blue_line_key in (select blue_line_key from %1$s.barriers)",P,cols,src,g)
 cat(t,"seeded",n,"\n") }
x("analyze %s.barriers",P); x("analyze %s.barrier_overrides",P); t0<-Sys.time()
lnk_pipeline_run(conn,g,cfg,loaded,schema=W,dams=TRUE,cleanup_working=FALSE,mapping_code=TRUE,log=FALSE)
cat("BUILT",P,round(as.numeric(Sys.time()-t0,units="mins"),1),"min\n"); dbDisconnect(conn)
