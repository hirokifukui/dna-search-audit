import java.io.*;import java.util.*;import java.math.BigDecimal;import nl.minvenj.nfi.lrmixstudio.domain.*;import nl.minvenj.nfi.lrmixstudio.model.*;import nl.minvenj.nfi.lrmixstudio.model.splitdrop.*;import nl.minvenj.nfi.lrmixstudio.gui.*;
public class LrMisc {
 static Sample S(String id,String loc,String... a){Sample s=new Sample(id,"f");Locus l=new Locus(loc);for(String x:a)l.addAllele(new Allele(x));s.addLocus(l);return s;}
 static PopulationStatistics freq(){PopulationStatistics p=new PopulationStatistics("x");for(int i=10;i<=30;i++)p.addStatistic("D18S51",""+i,new BigDecimal(1/21.0));return p;}
 static void lr(String t,Sample susp,Sample... reps) throws Exception {
  for(int one=0;one<=reps.length;one++){ // one==0 all together, else separately
   ConfigurationData c=new ConfigurationData();PopulationStatistics p=freq();c.setStatistics(p);
   List<Sample> R=one==0?Arrays.asList(reps):Arrays.asList(reps[one-1]);for(Sample s:R)s.setEnabled(true);c.addReplicates(R);c.addProfiles(Arrays.asList(susp));
   Hypothesis hp=new Hypothesis("Prosecution",p),hd=new Hypothesis("Defense",p);hp.addContributor(susp,.1);hd.addNonContributor(susp,.1);hd.setUnknownCount(1);hd.setUnknownDropoutProbability(.1);hp.setDropInProbability(.05);hd.setDropInProbability(.05);
   c.setProsecution(hp);c.setDefense(hd);LikelihoodRatio q=new nl.minvenj.nfi.lrmixstudio.model.splitdrop.threadpool.SplitDropThreadPool().doAnalysis(c);
   System.out.println(t+(one==0?" all reps":" rep"+one+" only")+" PrP="+q.getOverallRatio().getProsecutionProbability()+" PrD="+q.getOverallRatio().getDefenseProbability()+" LR="+q.getOverallRatio().getRatio());}}
 public static void main(String[] a) throws Exception {
  Sample P=S("P","D18S51","13","15");
  lr("order A (13,15 then 12,25)",P,S("r1","D18S51","13","15"),S("r2","D18S51","12","25"));
  lr("order B (12,25 then 13,15)",P,S("r1","D18S51","12","25"),S("r2","D18S51","13","15"));
  lr("control (13,15 then 12,24)",P,S("r1","D18S51","13","15"),S("r2","D18S51","12","24"));
  System.exit(0);}}
