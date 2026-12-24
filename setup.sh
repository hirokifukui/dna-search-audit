#!/bin/sh
# Fetches the three programs at fixed commits and builds them in work/. Installs nothing elsewhere.
# JARS=dir uses jar files that are already there instead of Maven Central.
set -e
JH=${JAVA8_HOME:-/usr/lib/jvm/java-8-openjdk-amd64}; test -x $JH/bin/javac || { echo "Set JAVA8_HOME to a Java 8 JDK."; exit 1; }
export JAVA_TOOL_OPTIONS= _JAVA_OPTIONS=
cd "$(dirname "$0")"; mkdir -p work/lib work/run
get() { [ -d work/$1 ] || { git clone -q "$2" work/$1 && git -C work/$1 checkout -q $3; }; test "$(git -C work/$1 rev-parse HEAD)" = $3; }
get smartrank https://github.com/smartrank/smartrank 510383f503ee460fb6811fea6150acea53909335
get lrmixstudio https://github.com/smartrank/lrmixstudio 2620851077f5f395fda6e75902b6bc4c537a706c
get casesolver https://github.com/oyvble/casesolver db195b56885679758b5a005df3b759bffc7fa6ee
while read -r sum path; do f=work/lib/$(basename "$path")
  [ -s "$f" ] || { if [ -n "$JARS" ]; then cp "$JARS/$(basename "$path")" "$f"; else curl -sfL -o "$f" "https://repo1.maven.org/maven2/$path"; fi; }
  echo "$sum  $f" | sha256sum -c --quiet
done < jars.txt
CP=$(ls work/lib/*.jar | tr '\n' ':')
rm -rf work/gen work/sr work/lr; mkdir -p work/gen work/sr work/lr
S=work/smartrank/src/main
for x in CODISImportFile/codis:codis STRBaseFrequenciesFile/strbase:strbase SmartRankImportFile/smartrank:smartrankimport; do
  $JH/bin/java -cp "$CP" com.sun.tools.xjc.XJCFacade -extension -quiet -d work/gen -p nl.minvenj.nfi.smartrank.io.${x#*:}.jaxb $S/resources/xsd/${x%:*}.xsd
done
find $S/java work/gen -name '*.java' > work/sr.txt
$JH/bin/javac -nowarn -proc:none -encoding UTF-8 -d work/sr -cp "$CP" @work/sr.txt 2> work/sr.log || { cat work/sr.log; exit 1; }
cp -r $S/resources/. work/sr/
L=work/lrmixstudio/src/main
find $L/java -name '*.java' > work/lr.txt
$JH/bin/javac -nowarn -proc:none -encoding UTF-8 -d work/lr -cp "$CP" @work/lr.txt 2> work/lr.log || { cat work/lr.log; exit 1; }
cp -r $L/resources/. work/lr/
get euroformix https://github.com/oyvble/euroformix 800c314c91235e2b9a67270437226d4dada325b4
mkdir -p work/rlib
[ -d work/rlib/euroformix ] || (cd work && R CMD INSTALL --no-docs -l rlib euroformix > euroformix.log 2>&1) || { tail work/euroformix.log; exit 1; }
CPS="work/sr:$CP"; CPL="work/lr:$CP"
$JH/bin/javac -nowarn -proc:none -encoding UTF-8 -d work/sr -cp "$CPS" $(find checks/java/smartrank -name '*.java')
$JH/bin/javac -nowarn -proc:none -encoding UTF-8 -d work/lr -cp "$CPL" $(find checks/java/lrmixstudio -name '*.java')
# The program's own validation test, with the four columns per locus of its databases reduced to two.
python3 - <<'P'
import csv,re
b='work/smartrank/src/test/';v='nl/minvenj/nfi/smartrank/validation/'
s=open(b+'java/'+v+'ValidationTestH2.java').read().replace('ValidationTestH2','TwoColumnTest')
keep=['database_codis_generated_100.csv','SMARTRANK-27-database.csv','SMARTRANK-210-database.csv']
s='\n'.join(('' if re.match(r'\s*\{"[^"]*\.csv",',l) and not any('{"'+k in l for k in keep) else l) for l in s.split('\n'))
a='        assertEquals("Expected " + _expectedResults.size()';assert a in s
s=s.replace(a,'        for (final LikelihoodRatio q : positiveLRs) System.out.println("RESULT " + q.getProfile().getName() + " expected " + _expectedResults.get(q.getProfile().getName()) + " calculated " + q.getOverallRatio().getRatio());\n'+a)
for k in keep:
    s=s.replace('{"'+k,'{"two_'+k);r=list(csv.reader(open(b+'resources/'+v+k)))
    c=[i for i,h in enumerate(r[0]) if not re.search(r'_[34]$',h)]
    csv.writer(open(b+'resources/'+v+'two_'+k,'w'),lineterminator='\n').writerows([[x[i] for i in c if i<len(x)] for x in r])
open(b+'java/'+v+'TwoColumnTest.java','w').write(s)
P
cp -r work/smartrank/src/test/resources/. work/sr/
( cd work/sr/nl/minvenj/nfi/smartrank/validation/h2; cp SmartRank.properties SmartRank.Properties 2>/dev/null || true )  # the test asks for a capital P
ln -sfn ../smartrank/report work/run/report
mkdir -p work/run/SmartRankResults work/sr/nl/minvenj/nfi/smartrank/validation/SmartRankResults
V=work/smartrank/src/test/java/nl/minvenj/nfi/smartrank/validation
$JH/bin/javac -nowarn -proc:none -encoding UTF-8 -d work/sr -cp "$CPS" $V/ValidationTestH2.java $V/TwoColumnTest.java
echo ready
