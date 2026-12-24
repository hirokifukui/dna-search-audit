import java.io.*;import java.nio.file.*;import nl.minvenj.nfi.smartrank.domain.*;import nl.minvenj.nfi.smartrank.io.samples.*;import nl.minvenj.nfi.smartrank.io.searchcriteria.*;
public class SrMisc { public static void main(String[] a) throws Exception {
 // 1 log file read-back
 String log="2026/12/24 12:00:00\n  SmartRank version x\n  LR Threshold: 1000\n=================\n  Statistics file: f\n  Rare Allele Frequency: 0.002\n=================\nHypothesis Prosecution\n  Contributors [Candidate(0.10)]\n  Non-Contributors []\n  Unknowns 1\n  Unknown Dropout 0.20\n  Dropin 0.05\n  Theta 0.01\n=================\nHypothesis Defense\n  Contributors []\n  Non-Contributors []\n  Unknowns 2\n  Unknown Dropout 0.20\n  Dropin 0.05\n  Theta 0.01\n=================\n";
 SearchCriteriaReader r=SearchCriteriaReaderFactory.getReader("log",log);
 System.out.println("LOG "+r.getClass().getSimpleName()+" dropin="+r.getDropin()+" theta="+r.getTheta()+" lrThreshold="+r.getLRThreshold()+" rare="+r.getRareAlleleFrequency()+" hdUnknowns="+r.getHdUnknowns()+" d="+r.getHdUnknownDropout()+" cand="+r.getCandidateDropout());
 // 2 sample writer
 for(int n=1;n<=5;n++){Sample s=new Sample("S","f");for(String l:new String[]{"TH01","FGA"}){Locus L=new Locus(l);for(int i=0;i<n;i++)L.addAllele(new Allele(""+(6+i)));s.addLocus(L);}
  File f=new File("work/run/sw"+n+".csv");f.delete();try{new SampleWriter(f).write(s);System.out.println("WRITE alleles="+n+" -> "+new String(Files.readAllBytes(f.toPath())).replace("\n","\\n"));
   for(Sample q:new SampleReader(f).getSamples())for(Locus l:q.getLoci())System.out.println("   READBACK "+l+" "+l.getAlleles());}catch(Exception e){System.out.println("WRITE alleles="+n+" "+e+" file="+new String(Files.readAllBytes(f.toPath())).replace("\n","\\n"));}}
 System.exit(0);
}}
