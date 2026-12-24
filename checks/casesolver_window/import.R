importData = function(f) {
 d=read.csv(f,colClasses="character"); f=euroformix::tableReader(Sys.getenv("POPF")); m=toupper(colnames(f)[-1])
 list(mix=as.matrix(d[d$Type=="mix",c("SampleName","Marker","Alleles","Heights")]),ref=as.matrix(d[d$Type=="ref",c("SampleName","Marker","Alleles")]),markers=m)
}
