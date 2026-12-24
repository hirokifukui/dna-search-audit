import java.io.File;import java.util.*;import nl.minvenj.nfi.lrmixstudio.domain.*;import nl.minvenj.nfi.lrmixstudio.io.*;import nl.minvenj.nfi.lrmixstudio.model.splitdrop.*;import nl.minvenj.nfi.lrmixstudio.model.*;import nl.minvenj.nfi.lrmixstudio.model.splitdrop.threadpool.*;
public class LRrun { public static void main(String[] a) throws Exception {
 PopulationStatistics p=new PopulationStatisticsReader(a[0]).getStatistics();
 for(int i=2;i<a.length;i++){ Collection<Sample> rep=new SampleReader(new File(a[i]),true).getSamples(); Collection<Sample> sus=new SampleReader(new File(a[1]),false).getSamples();
  Hypothesis hp=new Hypothesis("Prosecution",p),hd=new Hypothesis("Defense",p); hp.setUnknownCount(1);hd.setUnknownCount(2);
  for(Hypothesis h:new Hypothesis[]{hp,hd}){h.setUnknownDropoutProbability(.1);h.setDropInProbability(.05);h.setThetaCorrection(.01);}
  for(Sample s:sus){hp.addContributor(s,.1);hd.addNonContributor(s,.1);}
  ConfigurationData c=new ConfigurationData();c.setDefense(hd);c.setProsecution(hp);c.addProfiles(sus);c.addReplicates(rep);c.setStatistics(p);
  for(Sample s:rep)for(Locus l:s.getLoci())if(!c.isLocusEnabled(l.getName()))System.out.println("LR status "+l+" "+c.getLocusStatus(l.getName()));LikelihoodRatio r=new SplitDropThreadPool().doAnalysis(c);StringBuilder b=new StringBuilder();
  for(Ratio q:r.getRatios())b.append(q.getLocusName()+" "+String.format("%.3g",q.getRatio())+"; ");
  System.out.println("LR "+a[1]+" | "+a[i]+" | log10 "+String.format("%.2f",Math.log10(r.getOverallRatio().getRatio()))+" | "+b);}
 System.exit(0);}}
