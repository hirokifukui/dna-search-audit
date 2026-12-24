package nl.minvenj.nfi.lrmixstudio.gui;
import java.io.*;import java.nio.file.*;import java.util.*;import nl.minvenj.nfi.lrmixstudio.domain.*;import nl.minvenj.nfi.lrmixstudio.io.*;
public class Sess { 
 static void w(String f,String s)throws Exception{Files.write(Paths.get(f),s.getBytes());}
 public static void main(String[] a)throws Exception{ String d="work/run/";w(d+"f.csv","Allele,TH01,FGA\n6,0.3,\n7,0.3,\n8,0.4,\n20,,0.5\n21,,0.5\n");
  w(d+"e.csv","SampleName,Marker,Allele1,Allele2\nE1,TH01,6,9\nE1,FGA,20,21\n");
  for(String nm:new String[]{"P1","Suspect One"}) for(Relatedness.Relation rel:Relatedness.Relation.values()){ if(nm.startsWith("Sus")&&rel!=Relatedness.Relation.SIBLING)continue;
   w(d+"p.csv","SampleName,Marker,Allele1,Allele2\n"+nm+",TH01,6,8\n"+nm+",FGA,20,20\n");
   SessionData s=new SessionData();PopulationStatistics st=new PopulationStatisticsReader(d+"f.csv").getStatistics();s.setStatistics(st);s.setRareAlleleFrequency(0.0005);s.setCaseNumber("C1");
   SampleReader e=new SampleReader(d+"e.csv",true),p=new SampleReader(d+"p.csv",false);for(Sample x:e.getSamples())x.setEnabled(true);for(Sample x:p.getSamples())x.setEnabled(true);s.addReplicates(e.getSamples());s.addProfiles(p.getSamples());Sample P=p.getSamples().iterator().next();
   Hypothesis hp=new Hypothesis("Prosecution",st),hd=new Hypothesis("Defense",st);hp.addContributor(P,.1);hd.addNonContributor(P,.1);hd.setUnknownCount(1);hd.setUnknownDropoutProbability(.1);for(Hypothesis h:new Hypothesis[]{hp,hd}){h.setDropInProbability(.005);h.setThetaCorrection(.015);}
   if(rel!=Relatedness.Relation.NONE){hd.getRelatedness().setRelation(rel);hd.getRelatedness().setRelative(P);}
   s.setProsecution(hp);s.setDefense(hd);s.save(d+"s.log");
   SessionData r=new SessionData();boolean ok=r.restore(new PathResolver(null),new File(d+"s.log"));
   System.out.println("SAVE "+nm+" / "+rel+" rare="+s.getRareAlleleFrequency()+" -> restore ok="+ok+" msg="+r.getErrorMessage()+(r.getDefense()==null?"":" rel="+r.getDefense().getRelatedness().getRelation()+" relative="+r.getDefense().getRelatedness().getRelative()+" theta="+r.getDefense().getThetaCorrection()+" dropin="+r.getDefense().getDropInProbability()+" rare="+r.getStatistics().getRareAlleleFrequency()));
   if(nm.equals("P1")&&rel==Relatedness.Relation.NONE){s.setCaseNumber("");s.save(d+"s0.log");SessionData r0=new SessionData();boolean o0=r0.restore(new PathResolver(null),new File(d+"s0.log"));System.out.println("SAVE empty case number -> restore ok="+o0+" msg="+r0.getErrorMessage());}
  } System.exit(0);}}
