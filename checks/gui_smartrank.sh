#!/bin/sh
# Presses Search in the program's window and disturbs the database. Needs xvfb and PostgreSQL. Run as root or as a user who may become "postgres".
cd "$(dirname "$0")/.."; W=$PWD; JH=${JAVA8_HOME:-/usr/lib/jvm/java-8-openjdk-amd64}; export JAVA_TOOL_OPTIONS= _JAVA_OPTIONS=
CP=$(ls $W/work/lib/*.jar | tr '\n' ':'); PB=$(ls -d /usr/lib/postgresql/*/bin | tail -1); D=/tmp/pg_smartrank; mkdir -p results/screens work/run/SmartRankResults
pg() { su postgres -c "$*"; }
cd work/run
for k in "h2 none" "h2 refuse" "h2 stop" "postgres none" "postgres refuse" "postgres stop"; do set -- $k
  if [ $1 = postgres ]; then rm -rf $D; pg "$PB/initdb -D $D -A trust" >/dev/null; pg "$PB/pg_ctl -D $D -o '-p 9778 -k /tmp' -l $D/log -w start" >/dev/null; pg "psql -h /tmp -p 9778 -c \"create role sa superuser login password 'pw'\"" >/dev/null; sed -i '/^host/s/trust/scram-sha-256/' $D/pg_hba.conf; pg "$PB/pg_ctl -D $D reload" >/dev/null; fi
  xvfb-run -a -s "-screen 0 1300x900x24" timeout 200 $JH/bin/java "-Dstopdb=$W/checks/stop_postgres.sh $PB $D" -DloggingConfigurationFile=$W/checks/quiet.xml -Dlogback.configurationFile=$W/checks/quiet.xml -Duser.home=$PWD -cp "$W/work/sr:$CP" GuiSearch $1 $2 $W/results/screens/smartrank_$1_$2.png 2>&1 | grep '^GUI .*succeeded\|xception in'
  [ $1 = postgres ] && pg "$PB/pg_ctl -D $D -m immediate stop" >/dev/null 2>&1
done > $W/results/S2_window.txt
cat $W/results/S2_window.txt
