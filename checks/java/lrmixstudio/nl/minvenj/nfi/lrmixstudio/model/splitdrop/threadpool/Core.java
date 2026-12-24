package nl.minvenj.nfi.lrmixstudio.model.splitdrop.threadpool;
import java.util.*;import java.math.BigDecimal;import nl.minvenj.nfi.lrmixstudio.domain.*;import nl.minvenj.nfi.lrmixstudio.model.*;import nl.minvenj.nfi.lrmixstudio.model.splitdrop.threadpool.*;
public class Core { static Locus L(String[] a){Locus l=new Locus("L");for(String x:a)l.addAllele(new Allele(x));return l;}
 static Sample S(String n,String... a){Sample s=new Sample(n,"f");s.addLocus(L(a));return s;}
 public static void main(String[] z) throws Exception { for(int q=0;q<60;q++)new Allele(""+(100+q)).getId();Random r=new Random(Long.parseLong(z[0]));int N=Integer.parseInt(z[1]);
 for(int k=0;k<N;k++){ int m=3+r.nextInt(3);double[] f=new double[m];double t=0;for(int i=0;i<m;i++){f[i]=.05+r.nextDouble();t+=f[i];} PopulationStatistics p=new PopulationStatistics("x");StringBuilder b=new StringBuilder("{\"f\":[");
  for(int i=0;i<m;i++){f[i]/=t;f[i]=Math.round(f[i]*1e4)/1e4;p.addStatistic("L",""+(10+i),new BigDecimal(""+f[i]));b.append(i>0?",":"").append(f[i]);}
  double th=r.nextInt(3)==0?0:.01+.05*r.nextDouble(),c=.01+.2*r.nextDouble(),d=.02+.4*r.nextDouble();int nk=r.nextInt(3),nn=r.nextInt(3),u=r.nextInt(3);if(nk+u==0)u=1;
  Relatedness.Relation[] R=Relatedness.Relation.values();Relatedness.Relation rel=(u>0&&nk+nn>0&&r.nextBoolean())?R[r.nextInt(R.length)]:Relatedness.Relation.NONE;
  Hypothesis h=new Hypothesis("Prosecution",p);h.setUnknownCount(u);h.setUnknownDropoutProbability(d);h.setDropInProbability(c);h.setThetaCorrection(th);List<Sample> K=new ArrayList<>();
  b.append("],\"theta\":"+th+",\"c\":"+c+",\"d\":"+d+",\"u\":"+u+",\"rel\":\""+rel+"\",\"known\":[");
  for(int i=0;i<nk+nn;i++){int x=r.nextInt(m),y=r.nextInt(m);double e=.02+.4*r.nextDouble();Sample s=S("k"+i,""+(10+x),""+(10+y));K.add(s);if(i<nk)h.addContributor(s,e);else h.addNonContributor(s,e);b.append((i>0?",":"")+"["+x+","+y+","+(i<nk?1:0)+","+e+"]");}
  int ri=-1;if(rel!=Relatedness.Relation.NONE){ri=r.nextInt(K.size());h.getRelatedness().setRelation(rel);h.getRelatedness().setRelative(K.get(ri));}
  b.append("],\"ri\":"+ri+",\"reps\":[");int nr=1+r.nextInt(2);List<Sample> reps=new ArrayList<>();for(int q=0;q<nr;q++){List<String> o=new ArrayList<>();StringBuilder w=new StringBuilder();for(int i=0;i<m;i++)if(r.nextInt(2)==0){o.add(""+(10+i));w.append(w.length()>0?",":"").append(i);}reps.add(S("r"+q,o.toArray(new String[0])));b.append((q>0?",":"")+"["+w+"]");}
  double v=0;for(LocusProbabilityJob j:LocusProbabilityJobGenerator.generate("L",reps,h,new nl.minvenj.nfi.lrmixstudio.model.DefaultAnalysisProgressListenerImpl())){try{v+=j.call().getValue();}catch(Exception e){if(Double.isNaN(v)==false){java.io.StringWriter sw=new java.io.StringWriter();e.printStackTrace(new java.io.PrintWriter(sw));System.out.println("EXC "+sw.toString().replace("\n"," ").substring(0,Math.min(500,sw.toString().length())));}v=Double.NaN;b.append("");}}
  System.out.println("CASE "+b+"],\"v\":"+v+"}"); } System.exit(0);} }
