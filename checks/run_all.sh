#!/bin/sh
# Runs every check on the programs built by setup.sh and compares the output with the stated results. About ten minutes.
cd "$(dirname "$0")/.."; W=$PWD; JH=${JAVA8_HOME:-/usr/lib/jvm/java-8-openjdk-amd64}; export JAVA_TOOL_OPTIONS= _JAVA_OPTIONS= RLIB=$PWD/work/rlib R_LIBS=$PWD/work/rlib LC_ALL=C.UTF-8
CP=$(ls $PWD/work/lib/*.jar | tr '\n' ':'); N=nl.minvenj.nfi; O=results; mkdir -p $O work/run
sr() { $JH/bin/java -Djava.awt.headless=true -Dlogback.configurationFile=$W/checks/quiet.xml -Duser.home=$W/work/run -cp "$W/work/sr:$CP" "$@" 2>&1 | grep -v '^Picked up\|DEBUG'; }
lr() { $JH/bin/java -Djava.awt.headless=true -Dlog4j.configuration=file:$W/checks/log4j.properties -Dlogback.configurationFile=$W/checks/quiet.xml -Duser.home=$W/work/run -cp "$W/work/lr:$CP" "$@" 2>&1 | grep -v '^Picked up\|DEBUG'; }
{ echo "$(uname -srm)"; $JH/bin/java -version 2>&1 | grep -v Picked; R --version | head -1; python3 --version; for d in smartrank lrmixstudio casesolver euroformix; do echo "$d $(git -C work/$d rev-parse HEAD)"; done; } > $O/session.txt
echo formulas;  { sr $N.smartrank.model.smartrank.Core 5 6000 | sed -n 's/^CASE //p' > work/run/sr.json; echo SmartRank; python3 checks/formulas.py work/run/sr.json | grep '^[A-Z]'
                  lr $N.lrmixstudio.model.splitdrop.threadpool.Core 7 8000 | sed -n 's/^CASE //p' > work/run/lr.json; echo "LRmix Studio"; python3 checks/formulas.py work/run/lr.json | grep '^[A-Z]'; } > $O/formulas.txt
echo S1; ( cd work/run; sr org.junit.runner.JUnitCore $N.smartrank.validation.ValidationTestH2; sr org.junit.runner.JUnitCore $N.smartrank.validation.TwoColumnTest ) | grep -o '^OK.*\|^Tests run.*\|RESULT .*' > $O/S1.txt
echo S2; ( cd work/run; sr SrE2E | grep '^E2E' | sed 's/-20[0-9-]*\.pdf/.pdf/'; f=$(ls -t SmartRankResults/SmartRank-E-*.pdf | head -1); echo "PDF report of the second search:"; pdftotext -layout "$f" - | grep -i 'None of the records\|Number of LRs\|Number of records' | sed 's/^ *//' ) > $O/S2.txt
echo S3; sr SrWatch | grep '^WATCH' > $O/S3.txt
echo S4; sr SrMisc | grep '^LOG' > $O/S4.txt
echo S5; sr SrRest | grep '^CRIT' > $O/S5.txt
echo B1; { sr SrDup | grep '^SmartRank'; lr LrMisc | grep 'all reps' | sed 's/^/LRmix Studio /'; lr $N.lrmixstudio.gui.tabs.noncontributor.Nct 1000 20 | grep '^loci\|^case'; } > $O/B1.txt
python3 checks/collisions.py > $O/B1_frequency.txt
echo L1; F=work/euroformix/inst/examples/ESX17_freq.csv
for p in P1 P2; do for s in alleles interleaved LRM2; do lr LRrun $F checks/data/ref_$p.csv checks/data/stain_$s.csv | grep '^LR .*log10' | cut -d'|' -f1-3; done; done > $O/L1.txt
echo L2; python3 checks/cousin.py > $O/L2.txt
echo L3; lr $N.lrmixstudio.gui.tabs.sensitivity.DropinJob | grep '^DROPIN' > $O/L3.txt
echo L4; lr $N.lrmixstudio.gui.Sess | grep '^SAVE' > $O/L4.txt
echo C1; Rscript checks/casesolver_people.R 2>/dev/null > $O/C1.txt
echo C2 C3; Rscript checks/casesolver_rmp_concordance.R 2>&1 | grep -v '^\[1\] "' > $O/C2_C3.txt
echo C4; Rscript checks/casesolver_ibs.R 2>/dev/null | grep 'bigmemory\|markers' > $O/C4.txt
python3 checks/compare.py
