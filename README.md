# Fourteen faults in SmartRank, LRmix Studio and CaseSolver

Archive: [doi:10.5281/zenodo.25600755](https://doi.org/10.5281/zenodo.25600755)

SmartRank and LRmix Studio (Netherlands Forensic Institute) and CaseSolver (Øyvind Bleka) are open-source programs that compare DNA types from stains with those of people. In 14,000 random cases with one locus, the likelihood ratio formulas of SmartRank and LRmix Studio agree with an independent calculation, except for one formula of small effect; CaseSolver leaves these ratios to EuroForMix. This repository documents fourteen faults, nearly all in the steps around the formulas: reading, storing, searching and tabulating.

It continues [an audit of EuroForMix](https://github.com/hirokifukui/efm-audit) ([doi:10.5281/zenodo.25591322](https://doi.org/10.5281/zenodo.25591322)).

The faults differ in weight. S2, S1, B1, L1 and C2 matter most; S3, S4, L2 and C4 need rare conditions or have small effects.

## If you use these programs

- **SmartRank:** After each search, compare the number of LRs calculated with the number of records; the report gives both. If it is lower and the excluded profiles do not explain the difference, repeat the search. "Search completed" does not mean that all were searched (S2, S3).
- **SmartRank with one row per person:** Let the query return one more allele column at the end that is always SQL `NULL`, for example `NULL AS D21S11_3` (S1).
- **SmartRank and LRmix Studio with replicates:** If two replicates have different types at a locus, repeat the calculation with the replicates in the other order. If the LR changes, neither value is right (B1).
- **SmartRank, loaded search criteria:** Check that all known profiles are present (S5).
- **LRmix Studio, restored sessions:** Check θ, drop-in and the frequency of rare alleles (L4).
- **LRmix Studio with peak heights:** Check the imported alleles in the table, or import files without heights (L1).
- **CaseSolver:** Do not use the random match probability of a reference with an empty locus, a single allele at a locus or alleles in descending order (C2).

Existing reports can be checked for S2 and C2 by reading them. For S1, B1 and L1 the calculation must be repeated.

## Content

| Path | Content |
|---|---|
| `FINDINGS.md` | The fourteen faults: place in the source, conditions, effect, check |
| `checks/` | Scripts that show the faults |
| `results/` | Output of these scripts and pictures of the windows |

## Reproduce

    ./setup.sh            # fetches the programs at fixed commits and builds them in work/
    checks/run_all.sh     # runs all checks except the two in the windows, overwrites results/, compares the main numbers; about ten minutes
    checks/gui_smartrank.sh    # presses Search in the program's window; run as root
    checks/gui_casesolver.sh   # presses Calculate RMP in the program's window

Needed: Debian or Ubuntu Linux, access to GitHub and Maven Central, git, curl, a C++ compiler, a Java 8 JDK (`JAVA8_HOME` if it is not in `/usr/lib/jvm/java-8-openjdk-amd64`), Python 3, pdftotext, and R with the packages EuroForMix depends on and bigmemory. The scripts for the windows also need xvfb; the one for SmartRank needs PostgreSQL, the one for CaseSolver ImageMagick, gWidgets2, gWidgets2tcltk and readxl. Versions used: `results/session.txt`.

## Limits

- We do not know whether any case was affected, nor which laboratories use which versions and settings.
- The programs were built from source at fixed commits. The installers that laboratories use were not tested.
- Two faults were shown by pressing the buttons of the programs' windows (S2, C2), the others by calling the programs' functions. Some numbers come from our own calculation instead: the size of L2, the frequency of B1 and the second LR of S5. `FINDINGS.md` says so in each place.
- The data are simulated or are examples that come with the programs.
- Nothing was corrected here. The code was read and the checks were written by an AI model (Claude, Anthropic) under the direction of the author. Not every line was read, above all not those of the windows; other faults may remain.

## Licence

`checks/` and `setup.sh` work with GPL-3.0 programs and are under GPL-3.0 (`LICENSE`). The documentation and results are under CC BY 4.0 (`LICENSE-docs`). See `NOTICE`.
