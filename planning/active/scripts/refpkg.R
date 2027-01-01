# the package's function against the reference in R, on random sets
a<-commandArgs(TRUE); set.seed(as.integer(a[1])); N<-as.integer(a[2]); suppressMessages(pkgload::load_all(".",quiet=TRUE)); library(DBI)
con<-dbConnect(RPostgres::Postgres(),host="127.0.0.1",port=55435,dbname="fwapg",user="postgres",password="postgres"); q<-function(...) dbGetQuery(con,paste0(...)); invisible(dbExecute(con,"set client_min_messages=warning"))
W<-c("100","100.3","100.5","200");Lc<-c("100","100.1","100.2","100.3","100.5","100.3.1","100.25","200","200.4","050"); T0<-paste0("working.rp",a[1]); bad<-0;rings<-0;lossy<-0
for(i in seq_len(N)){ n<-sample(1:12,1); ln<-sample(W,4,TRUE); d<-data.frame(b=sample(1:4,n,TRUE),m=sample(c(0,0.4,1,100,100.6,300,500),n,TRUE)); d$w<-ln[d$b]; d$l<-sample(Lc,n,TRUE); if(runif(1)<.15)d$l[1]<-NA; tol<-sample(c(1,1,1,0,5),1)
 v<-paste(sprintf("(%d,%d,%s::float8,'%s'::ltree,%s::ltree)",seq_len(n),d$b,d$m,d$w,ifelse(is.na(d$l),"NULL",paste0("'",d$l,"'"))),collapse=",")
 dbExecute(con,paste0("drop table if exists ",T0)); dbExecute(con,paste0("create table ",T0," as select * from (values ",v,") v(id,blue_line_key,downstream_route_measure,wscode_ltree,localcode_ltree)"))
 o<-q("select id from ",T0," order by blue_line_key,downstream_route_measure,wscode_ltree,localcode_ltree,id")$id
 p<-q("select b.id lo,a.id hi,(b.blue_line_key<>a.blue_line_key or b.downstream_route_measure<a.downstream_route_measure) m from ",T0," a join ",T0," b on a.id<>b.id and whse_basemapping.fwa_upstream(b.blue_line_key,b.downstream_route_measure,b.wscode_ltree,b.localcode_ltree,a.blue_line_key,a.downstream_route_measure,a.wscode_ltree,a.localcode_ltree,false,",tol,")"); pm<-p[p$m,]
 old<-if (tol==0) integer() else setdiff(o,p$hi); keep<-integer();left<-o;rg<-0
 repeat{left<-setdiff(left,c(keep,pm$hi[pm$lo%in%keep]));if(!length(left))break;new<-setdiff(left,pm$hi[pm$lo%in%left]);if(!length(new)){new<-left[vapply(left,function(x) all(d[x,]==d[left[1],]|is.na(d[x,])&is.na(d[left[1],])),NA)];rg<-rg+1};keep<-c(keep,new)}
 frs_barriers_minimal(con,from=T0,to=paste0(T0,"_m"),tolerance=tol); got<-q("select id,blue_line_key b,downstream_route_measure m,wscode_ltree::text w,localcode_ltree::text l from ",T0,"_m")
 k<-function(x) sort(paste(d$b,d$m,d$w,d$l)[x]) # x
 if(!setequal(got$id,keep)||!all(old%in%got$id)){bad<-bad+1;if(bad<3){print(d);print(sort(got$id));print(sort(keep))}}
 rings<-rings+(rg>0);lossy<-lossy+!all(vapply(o,function(x)x%in%setdiff(o,p$hi)||any(p$lo[p$hi==x]%in%setdiff(o,p$hi)),NA)) }
dbExecute(con,paste0("drop table if exists ",T0,",",T0,"_m")); cat(N,"sets, differ:",bad,"| with a ring:",rings,"| plain rule loses:",lossy,"\n")
