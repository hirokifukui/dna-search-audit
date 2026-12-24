R="work/casesolver/R/"
suppressMessages(library(euroformix));for(f in c("calcIBS","getStructuredData","calcRMP"))source(paste0(R,f,".R"))
cat("bigmemory",suppressWarnings(require(bigmemory)),"\n")
for(n in c(60,63,64,100,121,130)){g=replicate(n,"A/G");ref=rbind(A=g,B=g,C=replicate(n,"C/T"));colnames(ref)=paste0("M",1:n);e=new.env();assign("refDataTABLE",ref,e);assign("popFreq",NULL,e);assign("setupThresh",list(minIBS=ceiling(1.5*n)),e)
 z=capture.output(o<-tryCatch(suppressWarnings(calcIBS(e)),error=function(x)conditionMessage(x)));cat(n,"markers, A and B identical (score",2*n,", threshold",ceiling(1.5*n),"):",if(is.null(o))"NOT LISTED" else paste(o,collapse=" "),"\n")}
# order of alleles after import
mk=function(n,x)data.frame(SampleName=n,Marker=names(x),Alleles=unname(x));r=mk("R",c(TH01="9.3/6",FGA="20/19",D18S51="10/9"));m=mk("E",c(TH01="6/9.3",FGA="19/20",D18S51="9/10"));m$Heights="500/500"
z=capture.output(s<-suppressWarnings(getStructuredData(list(mix=m,ref=r),c("TH01","FGA","D18S51"))));print(s$refDataTABLE)
