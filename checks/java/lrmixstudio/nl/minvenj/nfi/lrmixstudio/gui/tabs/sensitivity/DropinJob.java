package nl.minvenj.nfi.lrmixstudio.gui.tabs.sensitivity;
import java.math.BigDecimal;import java.util.*;import nl.minvenj.nfi.lrmixstudio.domain.*;import nl.minvenj.nfi.lrmixstudio.gui.SessionData;
public class DropinJob { public static void main(String[] a)throws Exception{
 PopulationStatistics p=new PopulationStatistics("x");Sample e=new Sample("E","f"),P=new Sample("P","f");
 for(int l=0;l<10;l++){String n="L"+(char)('A'+l);for(int i=10;i<20;i++)p.addStatistic(n,""+i,new BigDecimal("0.1"));Locus q=new Locus(n),r=new Locus(n);q.addAllele(new Allele("10"));e.addLocus(q);r.addAllele(new Allele("10"));r.addAllele(new Allele("11"));P.addLocus(r);}
 e.setEnabled(true);P.setEnabled(true);SessionData s=new SessionData();s.setStatistics(p);s.addReplicates(Arrays.asList(e));s.addProfiles(Arrays.asList(P));
 for(double hyp:new double[]{0,.05,.5})for(String panel:new String[]{"0","0.05","0.5"}){Hypothesis h=new Hypothesis("Defense",p);h.addContributor(P,.5);h.setDropInProbability(hyp);double sum=0;int N=4000;
  for(int i=0;i<N;i++){int[] res=new int[3];new DropoutEstimationJob(res,s,h,new BigDecimal("0.99"),new BigDecimal("0.99"),new BigDecimal("0.01"),new BigDecimal(panel),Arrays.asList(P),false).call();sum+=res[0];}
  System.out.printf("DROPIN hypothesis=%.2f panel=%s mean simulated alleles over 10 loci=%.3f (0.2 from dropout .99 + 10*dropin expected %.2f)%n",hyp,panel,sum/N,.2+10*Double.parseDouble(panel));}
 System.exit(0);}}
