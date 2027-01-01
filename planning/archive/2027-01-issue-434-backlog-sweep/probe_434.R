# The probes behind findings.md (#434). Reads only, plus session temp tables, on a
# local fwapg. Run from the repo root: Rscript planning/active/probe_434.R
# Sections: the forms of fix for #432; #428's statement with and without the guard;
# barriers that delete each other at the default tolerance. The third section reads
# two tables of stored link runs, working_atna.barriers_ch and
# working_elkr.barriers_wct, which another database will not hold.
suppressMessages({library(DBI); pkgload::load_all(".", quiet=TRUE)})
con <- dbConnect(RPostgres::Postgres(), host="localhost", port=5432, dbname="fwapg", user="postgres", password="postgres", connect_timeout=8)
invisible(dbExecute(con, "set client_min_messages=warning")); invisible(dbExecute(con, "set statement_timeout='40s'")); invisible(dbExecute(con,"set search_path=public,whse_basemapping"))
# 432: three statements
base <- "delete from bm a where exists (select 1 from bm b where b.ctid<>a.ctid and whse_basemapping.fwa_upstream(b.blue_line_key,b.downstream_route_measure,b.wscode_ltree,b.localcode_ltree,a.blue_line_key,a.downstream_route_measure,a.wscode_ltree,a.localcode_ltree,false,%s) %s)"
ex <- c("as is"="", "one stays"="and not (b.blue_line_key=a.blue_line_key and b.downstream_route_measure=a.downstream_route_measure and b.ctid>a.ctid)",
        "all stay"="and not (b.blue_line_key=a.blue_line_key and b.downstream_route_measure=a.downstream_route_measure)")
L <- function(id,blk,m,w="100",l="100") sprintf("(%d,%d,%s::float8,'%s'::ltree,'%s'::ltree)",id,blk,m,w,l)
cases <- list("two identical"=c(L(1,1,100),L(2,1,100)), "three identical"=c(L(1,1,100),L(2,1,100),L(3,1,100)), "two identical at 1,000,000 m"=c(L(1,1,1e6),L(2,1,1e6)), "two identical + one above"=c(L(1,1,100),L(2,1,100),L(3,1,500)),
  "two identical, one below"=c(L(1,1,100),L(2,1,100),L(3,1,50)),
  "same position, local codes 100.2/100.3"=c(L(1,1,100,"100","100.2"),L(2,1,100,"100","100.3")))
for (cn in names(cases)) for (t in c("1","0.001","0.000000000001","0")) { s<-character(); for (e in names(ex)) { dbExecute(con,"drop table if exists bm"); dbExecute(con,paste0("create temp table bm as select * from (values ",paste(cases[[cn]],collapse=","),") v(id,blue_line_key,downstream_route_measure,wscode_ltree,localcode_ltree)")); dbExecute(con,sprintf(base,t,ex[[e]])); s<-c(s,sprintf("%s {%s}",e,paste(dbGetQuery(con,"select id from bm order by 1")$id,collapse=",")))}; cat(sprintf("%-40s tol %-15s %s\n",cn,t,paste(s,collapse="  | "))) }
# 428: statement as written and guarded
p <- .frs_cluster_up_pred("10", 0); g <- sub("AND FWA_Upstream(\n    subpath", "AND nlevel(cm.wscode_ltree) > 1\n  AND FWA_Upstream(\n    subpath", p, fixed=TRUE); stopifnot(g!=p)
g <- sub("  AND nlevel","  AND nlevel",g,fixed=TRUE)
r <- function(cw,cl,cm,sw,sl) { f <- sprintf("from (select 1 blue_line_key,%s::float8 downstream_route_measure,'%s'::ltree wscode_ltree,'%s'::ltree localcode_ltree) cm,(select 2 blue_line_key,0::float8 downstream_route_measure,'%s'::ltree wscode_ltree,'%s'::ltree localcode_ltree) st",cm,cw,cl,sw,sl); cat(sprintf("428 cluster %s/%s@%s spawning %s/%s: as is %s, guarded %s\n",cw,cl,cm,sw,sl,dbGetQuery(con,paste("select (",p,") x",f))$x,dbGetQuery(con,paste("select (",g,") x",f))$x)) }
r("100","100",0,"900.1","900.1"); r("100","100",1000,"900.1","900.1"); r("100.3","100.3",0,"900.1","900.1"); r("100","100",0,"100.5","100.5"); r("100.3","100.3",0,"100.5","100.5"); r("100","100",0,"999.1","999.1")
print(dbGetQuery(con,"select count(*) filter (where localcode_ltree is not null) lc, count(*) n, count(distinct watershed_group_code) g from whse_basemapping.fwa_stream_networks_sp where nlevel(wscode_ltree)=1 and downstream_route_measure<10"))
dbDisconnect(con)
suppressMessages({library(DBI); pkgload::load_all(".", quiet=TRUE)})
con <- dbConnect(RPostgres::Postgres(), host="localhost", port=5432, dbname="fwapg", user="postgres", password="postgres", connect_timeout=8)
invisible(dbExecute(con,"set search_path=public,whse_basemapping"))
p <- .frs_cluster_up_pred("10", 0); g <- sub("  AND FWA_Upstream(\n    subpath", "  AND nlevel(cm.wscode_ltree) > 1\n  AND FWA_Upstream(\n    subpath", p, fixed=TRUE); stopifnot(nchar(g)>nchar(p)); cat(g,"\n")
ph <- dbGetQuery(con,"select wscode_ltree::text w, localcode_ltree::text l from whse_basemapping.fwa_stream_networks_sp where wscode_ltree <@ '999' and localcode_ltree is not null limit 1")
n <- function(x) if (is.na(x)) "null::ltree" else sprintf("'%s'::ltree",x)
r <- function(lab,cw,cm,sw,sl,cl=cw) { f <- sprintf("from (select 1 blue_line_key,%s::float8 downstream_route_measure,%s wscode_ltree,%s localcode_ltree) cm,(select 2 blue_line_key,0::float8 downstream_route_measure,%s wscode_ltree,%s localcode_ltree) st",cm,n(cw),n(cl),n(sw),n(sl)); cat(sprintf("%-55s as is %-5s guarded %s\n",lab,dbGetQuery(con,paste("select (",p,") x",f))$x,dbGetQuery(con,paste("select (",g,") x",f))$x)) }
r("one-label at mouth, another river","100",0,"900.100000","900.100000"); r("above the distance","100",1000,"900.100000","900.100000"); r("two-label","100.300000",0,"900.100000","900.100000"); r("no local code","100",0,"900.100000",NA); r("local code sorting below","100",0,"900.100000","050"); r("river sorting below","200",0,"100.300000","100.300000"); r("placeholder","100",0,ph$w,ph$l)
b <- readRDS("tests/testthat/fixtures/sql_baseline_323.rds"); cat("baseline strings",length(unlist(b)),"with subpath",sum(grepl("subpath",unlist(b))),"\n")
dbDisconnect(con)
library(DBI)
con <- dbConnect(RPostgres::Postgres(), host="localhost", port=5432, dbname="fwapg", user="postgres", password="postgres", connect_timeout=8, bigint="integer")
for (s in c("set client_min_messages=warning","set statement_timeout='40s'","set search_path=public,whse_basemapping")) invisible(dbExecute(con,s))
q <- function(...) dbGetQuery(con, paste0(...))
cat("network rows whose local code is not under the watershed code:\n"); print(q("select count(*) n, count(distinct blue_line_key) lines, count(distinct watershed_group_code) groups from fwa_stream_networks_sp where localcode_ltree is not null and not localcode_ltree <@ wscode_ltree"))
base <- "delete from bm a where exists (select 1 from bm b where b.ctid<>a.ctid and whse_basemapping.fwa_upstream(b.blue_line_key,b.downstream_route_measure,b.wscode_ltree,b.localcode_ltree,a.blue_line_key,a.downstream_route_measure,a.wscode_ltree,a.localcode_ltree,false,%s) %s)"
line <- "and (b.blue_line_key<>a.blue_line_key or b.downstream_route_measure<a.downstream_route_measure)"
mk <- function(v) { dbExecute(con,"drop table if exists bm"); dbExecute(con,paste0("create temp table bm as select * from (values ",v,") v(id,blue_line_key,downstream_route_measure,wscode_ltree,localcode_ltree)")) }
L <- function(id,blk,m,w,l=w) sprintf("(%d,%d,%s::float8,'%s'::ltree,'%s'::ltree)",id,blk,m,w,l)
show <- function(lab,v,t,e="") { mk(paste(v,collapse=",")); dbExecute(con,sprintf(base,t,e)); cat(sprintf("%-62s {%s}\n",lab,paste(q("select id from bm order by 1")$id,collapse=","))) }
odd <- c(L(1,1,100,"100.5","100.2"),L(2,1,500,"100.5","100.2"))
show("odd codes, 100 m and 500 m, tol 1",odd,"1"); show("  measure decides on one line",odd,"1",line)
pos <- "and not (b.blue_line_key=a.blue_line_key and b.downstream_route_measure=a.downstream_route_measure)"
trib <- c(L(1,1,100,"100"),L(2,1,100,"100"),L(3,2,100,"100.5")); show("pair + tributary at same measure, tol 0, fix",trib,"0",pos); show("  measure only (wrong)",trib,"0","and not (b.downstream_route_measure=a.downstream_route_measure)")
two <- c(L(1,1,100,"100","100.2"),L(2,1,100,"100","100.3")); show("one position, two local codes, tol 0, fix",two,"0",pos); show("  also needs equal codes (wrong)",two,"0","and not (b.blue_line_key=a.blue_line_key and b.downstream_route_measure=a.downstream_route_measure and b.localcode_ltree=a.localcode_ltree)")
for (x in list(c("working_atna.barriers_ch","910.275583.999439.282241"),c("working_elkr.barriers_wct","300.625474.584724.668704"))) {
  for (e in c("",line)) { dbExecute(con,"drop table if exists raw; "); dbExecute(con,sprintf("create temp table raw as select blue_line_key,downstream_route_measure,wscode_ltree,localcode_ltree from %s where wscode_ltree <@ '%s' or '%s'::ltree <@ wscode_ltree",x[1],x[2],x[2])); dbExecute(con,"drop table if exists bm"); dbExecute(con,"create temp table bm as select * from raw"); dbExecute(con,"analyze bm")
    dbExecute(con,sprintf(base,"1",e)); k<-q("select count(*) n from bm")$n
    o<-q("select count(*) n,count(distinct r.blue_line_key) l from raw r where not exists (select 1 from bm k where (k.blue_line_key=r.blue_line_key and k.downstream_route_measure<=r.downstream_route_measure+1) or fwa_upstream(k.blue_line_key,k.downstream_route_measure,k.wscode_ltree,k.localcode_ltree,r.blue_line_key,r.downstream_route_measure,r.wscode_ltree,r.localcode_ltree,false,1))")
    cat(x[1],"rows",q("select count(*) n from raw")$n,if(nzchar(e))"measure decides on one line:" else "as is:","kept",k,"| barriers with no kept one at or below:",o$n,"on",o$l,"lines; odd-code rows",q("select count(*) n from raw where not localcode_ltree <@ wscode_ltree")$n,"\n") } }
print(q("select wscode_ltree::text w,localcode_ltree::text l,count(*) n,min(downstream_route_measure) lo,max(downstream_route_measure) hi,count(distinct blue_line_key) lines from working_atna.barriers_ch where not localcode_ltree <@ wscode_ltree group by 1,2 order by 3 desc limit 5"))
print(q("select (select count(*) from working_atna.barriers_ch where wscode_ltree <@ '910.275583.999439.282241') raw,(select count(*) from working_atna.barriers_ch_min where wscode_ltree <@ '910.275583.999439.282241') stored_min"))
dbDisconnect(con)
con <- dbConnect(RPostgres::Postgres(), host="localhost", port=5432, dbname="fwapg", user="postgres", password="postgres", connect_timeout=8, bigint="integer")
invisible(dbExecute(con,"set statement_timeout='30s'"))
cat("ATNA main-line rows by code, and the line the odd rows are on\n")
print(dbGetQuery(con,"select blue_line_key=(select blue_line_key from working_atna.barriers_ch where wscode_ltree='910.275583.999439.282241' and localcode_ltree='910.275583.999439.285079' limit 1) same_line, localcode_ltree=wscode_ltree eq, localcode_ltree <@ wscode_ltree under, count(*) n, min(downstream_route_measure) lo, max(downstream_route_measure) hi from working_atna.barriers_ch where wscode_ltree='910.275583.999439.282241' group by 1,2,3 order by 1 desc,5"))
dbDisconnect(con)

# Added by review round 1: a local code that falls going upstream, on ordinary codes too. It reads two
# more stored tables, working_tatr.barriers_st and working_mmus.barriers_gr, and their reduced tables.
library(DBI)
con <- dbConnect(RPostgres::Postgres(), host="localhost", port=5432, dbname="fwapg", user="postgres", password="postgres", connect_timeout=8, bigint="integer")
for (s in c("set client_min_messages=warning","set statement_timeout='100s'","set search_path=public,whse_basemapping")) invisible(dbExecute(con,s))
q <- function(...) dbGetQuery(con, paste0(...))
up <- function(a,am,b,bm,t=1) sprintf("whse_basemapping.fwa_upstream(%1$s.blue_line_key,%2$s,%1$s.wscode_ltree,%1$s.localcode_ltree,%3$s.blue_line_key,%4$s,%3$s.wscode_ltree,%3$s.localcode_ltree,false,%5$s)",a,am,b,bm,t)
cat("odd rows, both ways on the row's own codes at 0 and 500 m\n")
print(q("select localcode_ltree<wscode_ltree sorts_below, ",up("s","0","s","500")," and ",up("s","500","s","0")," both_ways, count(*) n, count(distinct blue_line_key) lines, count(distinct watershed_group_code) g from fwa_stream_networks_sp s where localcode_ltree is not null and not localcode_ltree <@ wscode_ltree group by 1,2"))
dbExecute(con,paste0("create temp table inv as select * from (select blue_line_key,watershed_group_code g,downstream_route_measure lo,wscode_ltree w,localcode_ltree l,lead(downstream_route_measure) over x hi,lead(wscode_ltree) over x w2,lead(localcode_ltree) over x l2 from fwa_stream_networks_sp where localcode_ltree is not null window x as (partition by blue_line_key order by downstream_route_measure,linear_feature_id)) t where hi>lo and ((w=w2 and l>l2 and w2<>l2) or (w>l2 and w<@w2 and not w<@l2))"))
cat("neighbour pairs, lower one counted upstream of the upper\n")
print(q("select (l<@w and l2<@w2) under,w=w2 samew,count(*) n,count(distinct blue_line_key) lines,count(distinct g) groups, count(*) filter (where whse_basemapping.fwa_upstream(blue_line_key,hi,w2,l2,blue_line_key,lo,w,l,false,1)) fn_true, count(*) filter (where whse_basemapping.fwa_upstream(blue_line_key,lo,w,l,blue_line_key,hi,w2,l2,false,1)) fwd_true, count(*) filter (where hi-lo<1) under1m from inv group by 1,2"))
print(q("with odd as (select distinct blue_line_key from fwa_stream_networks_sp where localcode_ltree is not null and not localcode_ltree<@wscode_ltree) select blue_line_key in (select blue_line_key from odd) on_odd_line,count(*) n,count(distinct blue_line_key) lines,count(distinct g) groups from inv group by 1"))
base <- paste0("delete from bm a where exists (select 1 from bm b where b.ctid<>a.ctid and ",up("b","b.downstream_route_measure","a","a.downstream_route_measure")," %s)")
line <- "and (b.blue_line_key<>a.blue_line_key or b.downstream_route_measure<a.downstream_route_measure)"
run <- function(lab,src) for (e in c("",line)) { dbExecute(con,"drop table if exists bm"); dbExecute(con,paste("create temp table bm as",src)); n<-q("select count(*) n from bm")$n; dbExecute(con,sprintf(base,e)); cat(lab,if(nzchar(e))"measure decides:"else"as is:",n,"->",q("select count(*) n from bm")$n,"lowest kept",format(q("select min(downstream_route_measure) m from bm")$m),"\n") }
v <- function(...) paste0("select * from (values ",paste(c(...),collapse=","),") v(blue_line_key,downstream_route_measure,wscode_ltree,localcode_ltree)")
L <- function(b,m,w,l) sprintf("(%d,%s::float8,'%s'::ltree,'%s'::ltree)",b,m,w,l)
run("made-up 100 / 100.3 at 100 m, 100 / 100.2 at 500 m",v(L(1,100,"100","100.3"),L(1,500,"100","100.2")))
run("made-up rising 100.2 then 100.3",v(L(1,100,"100","100.2"),L(1,500,"100","100.3")))
for (x in list(c("tatr","st",360827040),c("mmus","gr",359442812))) {
 t <- sprintf("working_%s.barriers_%s",x[1],x[2])
 run(paste(t,x[3]),sprintf("select blue_line_key,downstream_route_measure,wscode_ltree,localcode_ltree from %s where blue_line_key=%s",t,x[3]))
 print(q(sprintf("select wscode_ltree::text w,localcode_ltree::text l,localcode_ltree<@wscode_ltree under,count(*) n,min(downstream_route_measure) lo,max(downstream_route_measure) hi from %s where blue_line_key=%s group by 1,2,3 order by 5",t,x[3])))
 k <- sprintf("(k.blue_line_key=r.blue_line_key and k.downstream_route_measure<=r.downstream_route_measure+1) or %s",up("k","k.downstream_route_measure","r","r.downstream_route_measure"))
 print(q(sprintf("select count(*) raw, count(*) filter (where not exists (select 1 from %s_min k where %s)) none_kept_at_or_below from %s r where blue_line_key=%s",t,k,t,x[3])))
 print(q(sprintf("select count(*) minrows from %s_min",t)))
}
dbDisconnect(con)

# "none below" here reads one line by the measures alone, and asks the function between lines only
# (review round 4); the sections above ask it on one line too, and the table's counts are the same.
# Added by review round 2: each line of the section above with everything under it, as ATNA and ELKR are
# run; then that and a second rule, a barrier kept unless a KEPT one is below it, the measure deciding on
# one line. Where every row left has another one left below it (a ring), the third form keeps the first of
# them and goes on (review round 3); "rings" counts how often. It ends with every row kept or above a kept one.
library(DBI)
con <- dbConnect(RPostgres::Postgres(), host="localhost", port=5432, dbname="fwapg", user="postgres", password="postgres", connect_timeout=8, bigint="integer")
for (s in c("set client_min_messages=warning","set statement_timeout='60s'","set search_path=public,whse_basemapping")) invisible(dbExecute(con,s))
q <- function(...) dbGetQuery(con, paste0(...))
up <- function(a,b) sprintf("whse_basemapping.fwa_upstream(%1$s.blue_line_key,%1$s.downstream_route_measure,%1$s.wscode_ltree,%1$s.localcode_ltree,%2$s.blue_line_key,%2$s.downstream_route_measure,%2$s.wscode_ltree,%2$s.localcode_ltree,false,1)",a,b)
line <- "(b.blue_line_key<>a.blue_line_key or b.downstream_route_measure<a.downstream_route_measure)"
rules <- function(lab, src) {
  invisible(dbExecute(con,"drop table if exists r")); invisible(dbExecute(con,paste("create temp table r as select row_number() over (order by blue_line_key,downstream_route_measure) id, * from (",src,") s")))
  # every pair (lo is below hi), by the function and with the measure deciding on one line
  p <- q("select b.id lo,a.id hi,",line," m, (b.blue_line_key=a.blue_line_key) same, b.downstream_route_measure<=a.downstream_route_measure+1 le from r a join r b on a.id<>b.id and ",up("b","a"))
  x <- q("select id,blue_line_key k,downstream_route_measure d from r order by id"); n <- nrow(x)
  none <- function(keep) sum(!vapply(x$id, function(i) i %in% keep || any(p$lo[p$hi==i & !p$same] %in% keep) || any(x$k[match(keep,x$id)]==x$k[i] & x$d[match(keep,x$id)]<=x$d[i]+1), logical(1)))
  k1 <- setdiff(x$id,p$hi); pm <- p[p$m,]; k2 <- setdiff(x$id,pm$hi)
  keep <- integer(); left <- x$id; rings <- 0L
  repeat { left <- setdiff(left,c(keep,pm$hi[pm$lo %in% keep])); new <- setdiff(left,pm$hi[pm$lo %in% left]); if (!length(left)) break; if (!length(new)) { new <- left[1]; rings <- rings+1L }; keep <- c(keep,new) }
  cat(sprintf("%-46s rows %3d | as is: kept %d, none below %d | measure decides: kept %d, none below %d | both rules: kept %d, none below %d, rings %d\n",lab,n,length(k1),none(k1),length(k2),none(k2),length(keep),none(keep),rings))
}
v <- function(...) paste0("select * from (values ",paste(c(...),collapse=","),") v(blue_line_key,downstream_route_measure,wscode_ltree,localcode_ltree)")
L <- function(b,m,w,l) sprintf("(%d,%s::float8,'%s'::ltree,'%s'::ltree)",b,m,w,l)
rules("made-up: falling pair, and 100.3 at 0 m",v(L(1,100,"100","100.3"),L(1,500,"100","100.2"),L(2,0,"100.3","100.3")))
rules("made-up: falling pair, and a side channel",v(L(1,100,"100","100.3"),L(1,500,"100","100.2"),L(2,0,"100","100.25")))
rules("made-up: 100.5 / 100.2 on each of two lines",v(L(1,100,"100.5","100.2"),L(2,100,"100.5","100.2")))
rules("made-up: 100.5 / 100.2 twice on one line",v(L(1,100,"100.5","100.2"),L(1,500,"100.5","100.2")))
for (x in list(c("working_tatr.barriers_st","990.295215.297059.168420"),c("working_mmus.barriers_gr","200.692231.350733.577347.402991.245140.841879"),c("working_atna.barriers_ch","910.275583.999439.282241"),c("working_elkr.barriers_wct","300.625474.584724.668704"))) {
  rules(x[1],sprintf("select blue_line_key,downstream_route_measure,wscode_ltree,localcode_ltree from %s where wscode_ltree <@ '%s'",x[1],x[2]))
  print(q(sprintf("select count(*) filter (where '%1$s'::ltree <@ wscode_ltree and wscode_ltree<>'%1$s') on_rivers_it_drains_to, count(*) filter (where wscode_ltree <@ '%1$s' and not localcode_ltree<@wscode_ltree) odd from %2$s",x[2],x[1])))
}
cat("places on the network with the codes of such a ring: a falling pair, and another line of the same watershed code between the two\n")
invisible(dbExecute(con,"create temp table fall as select * from (select blue_line_key k,watershed_group_code g,wscode_ltree w,localcode_ltree l,downstream_route_measure lo,lead(downstream_route_measure) over x hi,lead(wscode_ltree) over x w2,lead(localcode_ltree) over x l2 from fwa_stream_networks_sp where localcode_ltree is not null window x as (partition by blue_line_key order by downstream_route_measure,linear_feature_id)) c where hi>lo and w=w2 and l>l2 and w2<>l2")); invisible(dbExecute(con,"analyze fall"))
print(q("select count(*) n,count(distinct k) lines,count(distinct g) groups from fall f where exists (select 1 from fwa_stream_networks_sp o where o.wscode_ltree=f.w and o.blue_line_key<>f.k and o.localcode_ltree>f.l2 and o.localcode_ltree<f.l)"))
dbDisconnect(con)
