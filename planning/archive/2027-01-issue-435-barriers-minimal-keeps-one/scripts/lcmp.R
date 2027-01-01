o<-"SCRATCH/lout"; rd<-function(s)do.call(rbind,lapply(0:4,function(i)readRDS(file.path(o,sprintf("ls_%s_%d.rds",s,i)))))
b<-rd("before");a<-rd("after"); k<-function(r)ave(paste(r$file,r$test),paste(r$file,r$test),FUN=function(x)paste(x,seq_along(x))); b$k<-k(b);a$k<-k(a)
for(n in c("b","a")){r<-get(n);cat(n,nrow(r),"tests",length(unique(r$file)),"files",sum(r$nb),"expectations",sum(r$failed),"failed",sum(r$error),"errors",sum(r$skipped),"skipped\n")}
cat("only before:",setdiff(b$k,a$k),"\nonly after:",setdiff(a$k,b$k),"\n"); m<-merge(b,a,by="k",suffixes=c(".b",".a")); d<-m[m$nb.b!=m$nb.a|m$failed.b!=m$failed.a|m$skipped.b!=m$skipped.a|m$error.b!=m$error.a|m$failed.b>0|m$error.b,]
cat("tests that differ or fail:",nrow(d),"\n"); if(nrow(d))for(i in seq_len(nrow(d)))cat(d$k[i],"| nb",d$nb.b[i],d$nb.a[i],"failed",d$failed.b[i],d$failed.a[i],"err",d$error.b[i],d$error.a[i],"|",substr(d$msg.b[i],1,200),"##",substr(d$msg.a[i],1,200),"\n")
