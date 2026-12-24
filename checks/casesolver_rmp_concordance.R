
suppressMessages(library(euroformix)); R="work/casesolver/R/"
for(f in c("calcRMP","calcEvidConc","calcIBS","getFreqs","tabToListRef","number2word"))source(paste0(R,f,".R"))
sink("/dev/null");sink()
pf=list(TH01=c("6"=.25,"7"=.2,"8"=.1,"9"=.15,"9.3"=.299,"10"=.001),FGA=c("19"=.3,"20"=.3,"21"=.399,"22"=.001),D18S51=c("9"=.2,"10"=.3,"12"=.499,"13"=.001))
e=new.env();assign("popFreq",pf,e);assign("mixDataLIST",list(E1=list(TH01=list(adata=c("6","9.3"),hdata=c(1,1)))),e)
ref=rbind(full=c("6/9.3","19/20","9/10"),order=c("9.3/6","20/19","10/9"),missing1=c("6/9.3","19/20",""),missing2=c("6/9.3","",""),missingNA=c("6/9.3",NA,NA),rare=c("6/9.3","19/20","12/99"),one=c("6/9.3","19/20","12"));colnames(ref)=names(pf)
assign("refDataTABLE",ref,e);cat("== RMP\n");r=calcRMP(e,sig=4)$ref;print(r)
cat("expected full",format(2*.25*.299*2*.3*.3*2*.2*.3,digits=4)," missing1",format(2*.25*.299*2*.3*.3,digits=4)," missing2",format(2*.25*.299,digits=4)," rare",format(2*.25*.299*2*.3*.3*2*.499*.001,digits=4)," one=homozygote",format(2*.25*.299*2*.3*.3*.499^2,digits=4),"\n")
cat("== concordance\n")
m=rbind(S1=c("6/7","19/20","9/10"),S2=c("6","19","9"),S3=c("8/9","21/22","12/13"),S4=c("6/7/8","19/20/21","9/10/12"),S5=c("6/7","19/20","9/10"));colnames(m)=names(pf);assign("mixDataTABLE",m,e);assign("setupThresh",list(MACthresh=.3,minIBS=1),e)
o=withCallingHandlers(calcEvidConc(e),warning=function(w){cat("WARNING:",conditionMessage(w),"\n");invokeRestart("muffleWarning")});print(o)
sc=function(a,b)mean(mapply(function(x,y)mean(strsplit(x,"/")[[1]]%in%strsplit(y,"/")[[1]]),m[a,],m[b,]))
cat("true: share of FIRST's alleles found in SECOND\n");for(k in seq_len(nrow(o)))cat(o[k,2],"->",o[k,3],"shown",o[k,1],"true",signif(sc(o[k,2],o[k,3]),3)," best of the two directions",signif(max(sc(o[k,2],o[k,3]),sc(o[k,3],o[k,2])),3),"\n")
n=rownames(m);cat("all pairs that should be listed:\n");for(i in 1:4)for(j in (i+1):5){a=sc(n[i],n[j]);b=sc(n[j],n[i]);if(max(a,b)>=.3)cat(n[i],n[j],signif(a,3),signif(b,3),"\n")}
