import java.util.*;import java.math.BigDecimal;import nl.minvenj.nfi.smartrank.domain.*;import nl.minvenj.nfi.smartrank.model.smartrank.*;import nl.minvenj.nfi.smartrank.raven.messages.*;import nl.minvenj.nfi.smartrank.messages.data.*;
public class SrDup {
 static Sample S(String id,String... a){Sample s=new Sample(id,"f");Locus l=new Locus("D18S51");for(String x:a)l.addAllele(new Allele(x));s.addLocus(l);return s;}
 static void lr(String t,Sample susp,Sample... R) throws Exception{PopulationStatistics p=new PopulationStatistics("x");for(int i=10;i<=30;i++)p.addStatistic("D18S51",""+i,new BigDecimal(1/21.0));
  MessageBus.getInstance().send(t,new EnabledLociMessage(Arrays.asList("D18S51")));MessageBus.getInstance().waitIdle(3000);
  AnalysisParameters ap=new AnalysisParameters();ap.setEnabledCrimesceneProfiles(Arrays.asList(R));
  ProsecutionHypothesis hp=new ProsecutionHypothesis();DefenseHypothesis hd=new DefenseHypothesis();hp.setStatistics(p);hd.setStatistics(p);hp.setDropInProbability(.05);hd.setDropInProbability(.05);hp.setCandidateDropout(.1);hp.setUnknownCount(0);hd.setUnknownCount(1);hd.setUnknownDropoutProbability(.1);
  LocusLikelihoods d=new SmartRankModel().calculateLikelihood(hd,ap);hp.setCandidate(susp);LocusLikelihoods q=new SmartRankModel().calculateLikelihood(hp,ap);
  System.out.println("SmartRank "+t+" PrP="+q.getLocusProbability("D18S51")+" PrD="+d.getLocusProbability("D18S51")+" LR="+new LikelihoodRatio(susp,q,d).getOverallRatio().getRatio());}
 public static void main(String[] a) throws Exception{Sample P=S("P","13","15");lr("order A",P,S("r1","13","15"),S("r2","12","25"));lr("order B",P,S("r1","12","25"),S("r2","13","15"));lr("control",P,S("r1","13","15"),S("r2","12","24"));System.exit(0);}}
