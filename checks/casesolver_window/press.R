# Imports a full and a partial single-source stain in the program's window and presses "Calculate RMP".
dir.create("cases/C1",recursive=TRUE,showWarnings=FALSE)
suppressMessages({library(tcltk);library(casesolver)})
set.seed(4);pf=getFreqs(Sys.getenv("POPF"));loc=names(pf);p=system.file(package="casesolver")
G=function()sapply(pf,function(x)paste(names(x)[sort(sample(length(x),2,TRUE,x))],collapse="/"))
A=G();B=G();partial=A;partial[c(2,4,6,9,12,15)]=""
row=function(n,t,x){x=x[x!=""];data.frame(Type=t,SampleName=n,Marker=names(x),Alleles=sapply(x,function(g){a=unique(strsplit(g,"/")[[1]]);if(t=="ref")g else paste(a,collapse="/")}),Heights=sapply(x,function(g)paste(rep(800,length(unique(strsplit(g,"/")[[1]]))),collapse="/")))}
write.csv(rbind(row("StainFull","mix",B),row("StainPartial","mix",partial)),"cases/C1/d.csv",row.names=FALSE)
writeLines(normalizePath("cases"),file.path(p,"configCase"));writeLines(Sys.getenv("IMP"),file.path(p,"configImport"));writeLines(c(Sys.getenv("POPF"),"FALSE"),file.path(p,"configPop"))
e=new.env();walk=function(w){k=strsplit(tclvalue(tcl("winfo","children",w))," ")[[1]];c(w,unlist(lapply(k,walk)))}
cls=function(w)tclvalue(tcl("winfo","class",w));txt=function(w)tryCatch(tclvalue(tcl(w,"cget","-text")),error=function(e)"")
shot=function(f){tcl("update");Sys.sleep(1);tcl("update");system(paste("import -window root",f))}
press=function(t){for(w in walk("."))if(cls(w)%in%c("TButton","Button")&&txt(w)==t){cat("press",t,"\n");tcl(w,"invoke");tcl("update");return(invisible())};stop("no button ",t)}
gui();tcl("update")
en=Filter(function(w)cls(w)%in%c("TEntry","Entry","TCombobox"),walk("."));cat("entries",length(en),"\n");tcl(en[1],"delete",0,"end");tcl(en[1],"insert",0,"C1")
cat("buttons:",paste(sapply(Filter(function(w)cls(w)=="TButton",walk(".")),txt),collapse=" | "),"\n")
press("Import");shot(file.path(Sys.getenv("SHOTS"),"casesolver_import.png"));press("Calculate RMP");shot(file.path(Sys.getenv("SHOTS"),"casesolver_rmp.png"))
q=function(g,f){f=f/sum(f);a=strsplit(g,"/")[[1]];if(a[1]==a[2])f[a[1]]^2 else 2*f[a[1]]*f[a[2]]}
tab=function(w)tryCatch({k=strsplit(tclvalue(tcl(w,"children",""))," ")[[1]];lapply(k,function(i)tclvalue(tcl(w,"item",i,"-values")))},error=function(e)NULL)
for(w in walk("."))if(cls(w)=="Treeview")for(v in tab(w))if(grepl("^\\W*#[12]",v)&&grepl("Unknown",v)&&grepl("e-",v))cat("window:",v,"\n")
cat("true RMP full",format(prod(mapply(q,B,pf)),digits=3)," partial",format(prod(mapply(q,partial[partial!=""],pf[partial!=""])),digits=3)," minimum frequency",min(unlist(pf)),"\n")
