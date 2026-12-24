package nl.minvenj.nfi.lrmixstudio.model.splitdrop.threadpool;
import java.util.*;import nl.minvenj.nfi.lrmixstudio.domain.*;
public class One{public static double p(String l,Collection<Sample> r,Hypothesis h)throws Exception{double v=0;for(LocusProbabilityJob j:LocusProbabilityJobGenerator.generate(l,r,h,new nl.minvenj.nfi.lrmixstudio.model.DefaultAnalysisProgressListenerImpl()))v+=j.call().getValue();return v;}}
