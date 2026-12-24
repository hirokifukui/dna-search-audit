for(f in c("getStructuredData","calcMACcomparison","calcIBS","tabToListRef"))source(paste0("work/casesolver/R/",f,".R"))
q=function(e){invisible(capture.output(suppressWarnings(r<-e)));r}
set.seed(1);ln=paste0("L",1:12);g=function()replicate(12,paste(sort(sample(10:19,2)),collapse="/"))
mk=function(l)do.call(rbind,lapply(names(l),function(n){x=l[[n]];k=x!="";data.frame(SampleName=n,Marker=ln[k],Alleles=x[k],Heights=gsub("[0-9]+","500",x[k]))}))
none=data.frame(SampleName=character(),Marker=character(),Alleles=character())
a=g();b=a;b[1]="10/11";a[1]="18/19";p=a;p[1]=""   # A and B differ at L1; P has no result there and fits both
for(o in list(c("A","B","P"),c("P","A","B"),c("A","P","B"))){l=list(A=a,B=b,P=p)[o];r=q(getStructuredData(list(mix=mk(l),ref=none),ln));cat("order",o,"|",paste(names(r$mixDataMATCHSTATUS),r$mixDataMATCHSTATUS,sep="=",collapse=", "),"| L1:",paste(rownames(r$refDataTABLE),r$refDataTABLE[,"L1"],collapse="; "),"\n")}
# the same marker twice for one sample
m=mk(list(A=a));m2=m[1,];m2$Alleles="12/13";o=capture.output(r<-getStructuredData(list(mix=rbind(m,m2),ref=none),ln));cat("duplicate row L1:",r$mixDataTABLE["A","L1"],"| messages:",length(grep("dupl|twice|WARN",o)),"\n")
# order of rows
s=mk(list(A=a,B=b));rf=function(l){x=mk(l);x[,1:3]};R=list(R1=g(),R2=a,R3=g());x=rf(R);x=x[!(x$SampleName=="R1"&x$Marker=="L1"),];x=x[order(match(x$Marker,ln)),];r=q(getStructuredData(list(mix=s,ref=x),ln));cat("references sorted by marker, R1 lacks L1: wrong",sum(sapply(names(R),function(n){y=r$refDataTABLE[n,];sum(y!=""&y!=R[[n]])})),"of 35 | A is",r$mixDataMATCHSTATUS["A"],"\n")
