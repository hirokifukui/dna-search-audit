#!/bin/sh
# Needs xvfb, ImageMagick, tcltk and the R packages gWidgets2, gWidgets2tcltk and readxl (GLIB: library that holds them, if not the default).
cd "$(dirname "$0")/.."; W=$PWD; mkdir -p work/run/cs results/screens; export R_LIBS=$W/work/rlib:$GLIB SHOTS=$W/results/screens IMP=$W/checks/casesolver_window/import.R POPF=$W/work/euroformix/inst/examples/ESX17_freq.csv
[ -d work/rlib/casesolver ] || xvfb-run -a R CMD INSTALL --no-docs -l work/rlib work/casesolver > work/casesolver.log 2>&1
cd work/run/cs; xvfb-run -a -s "-screen 0 1500x900x24" timeout 200 Rscript $W/checks/casesolver_window/press.R 2>/dev/null | grep '^window\|^true' | tee $W/results/C2_window.txt
