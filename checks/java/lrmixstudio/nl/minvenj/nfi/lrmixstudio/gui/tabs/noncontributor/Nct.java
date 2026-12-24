package nl.minvenj.nfi.lrmixstudio.gui.tabs.noncontributor;
import java.util.*;import java.math.BigDecimal;import nl.minvenj.nfi.lrmixstudio.domain.*;import nl.minvenj.nfi.lrmixstudio.gui.*;import nl.minvenj.nfi.lrmixstudio.io.*;import nl.minvenj.nfi.lrmixstudio.model.*;
public class Nct {
 // replays NonContributorTest's own cache rule with the program's own RandomProfileGenerator, Locus.hashCode and model
 static double prp(SessionData s,Hypothesis hp,Locus g,Map<String,Double> memo)throws Exception{String k=g.getName()+g.getAlleles().toString();Double v=memo.get(k);if(v!=null)return v;
  Sample x=new Sample("X","f");Locus c=new Locus(g.getName());for(Allele a:g.getAlleles())c.addAllele(new Allele(a.getAllele()));x.addLocus(c);Hypothesis h=hp.copy();h.getContributor(P).setSample(x);
  double p=nl.minvenj.nfi.lrmixstudio.model.splitdrop.threadpool.One.p(g.getName(),s.getActiveReplicates(),h);memo.put(k,p);return p;}
 static Sample P;
 public static void main(String[] a)throws Exception{ PopulationStatistics st=new PopulationStatisticsReader("work/lrmixstudio/src/test/resources/testfiles/frequencies_NFI.csv").getStatistics();
  List<String> loci=new ArrayList<>();for(String l:st.getLoci())if(st.getAlleles(l).size()>2&&!l.isEmpty())loci.add(l);System.out.println("loci "+loci.size());int N=Integer.parseInt(a[0]);
  for(int cs=0;cs<Integer.parseInt(a[1]);cs++){ RandomProfileGenerator g=new RandomProfileGenerator(loci,st);P=g.getRandomSample();P.setId("P");Sample Q=g.getRandomSample();Random r=new Random(cs);double d=.2;Sample E=new Sample("E","f");
   for(String l:loci){Locus L=new Locus(l);for(Sample z:new Sample[]{P,Q})for(Allele x:z.getLocus(l).getAlleles())if(r.nextDouble()>d&&!L.hasAllele(x.getAllele()))L.addAllele(new Allele(x.getAllele()));E.addLocus(L);}
   E.setEnabled(true);P.setEnabled(true);SessionData s=new SessionData();s.setStatistics(st);s.addReplicates(Arrays.asList(E));Hypothesis hp=new Hypothesis("Prosecution",st);hp.addContributor(P,d);hp.setUnknownCount(1);hp.setUnknownDropoutProbability(d);hp.setDropInProbability(.05);
   Map<String,Double> memo=new HashMap<>();Map<Integer,Double> cache=new HashMap<>();double[] A=new double[N],B=new double[N];int wrong=0;double mx=0;
   for(int i=0;i<N;i++){Sample w=g.getRandomSample();double x=0,y=0;for(Locus L:w.getLoci()){double t=prp(s,hp,L,memo);y+=Math.log10(t);Double c=cache.get(L.hashCode());if(c==null){c=t;cache.put(L.hashCode(),t);}x+=Math.log10(c);}A[i]=x;B[i]=y;if(Math.abs(x-y)>1e-9){wrong++;mx=Math.max(mx,Math.abs(x-y));}}
   Arrays.sort(A);Arrays.sort(B);System.out.printf("case %d: random men with a wrong value %d/%d, largest change of log10 %.1f; shift of percentiles (program-true) 1%%:%.3f 50%%:%.3f 99%%:%.3f max:%.3f%n",cs,wrong,N,mx,A[N/100]-B[N/100],A[N/2]-B[N/2],A[N*99/100]-B[N*99/100],A[N-1]-B[N-1]);}
  System.exit(0);}}
