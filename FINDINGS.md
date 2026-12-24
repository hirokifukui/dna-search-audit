# Findings

Programs and commits: SmartRank 1.1.1 (`510383f`), LRmix Studio at commit `2620851` (2.1.6-SNAPSHOT; the source files named here are the same in the release tag v2.1.5), CaseSolver 2.2.0 (`db195b5`). Paths are shortened to the file name. "Since" is the date of the oldest commit in the public repository that holds the line; earlier versions were read, not run. The programs were built from source; the installers were not tested. Nothing was corrected here.

The order within each program is by consequence, as we judge it.

## SmartRank

### S2. A search that loses the database ends as "Search completed"

- **Place:** `JDBCResultSetChunker.java`, `isAfterLast`, lines 238–239. Any error is answered with `true`, "no more records". Since 2019-10-14.
- **When:** Records are fetched in batches (2,000 by default), each over a new connection. Two batches are requested in advance, so the search goes on for a while after the disturbance. An error on opening or querying the next batch is lost. An error while a batch is being read is reported.
- **Effect in the program's window:** 20,000 people, batches of 500, one matching person near the end.

| Database | Disturbance after 1,000 people | Shown | People searched | Match |
|---|---|---|---|---|
| H2, PostgreSQL | none | Search completed | 20,000 | found |
| H2, PostgreSQL | new connections refused | Search completed | 2,500 | missed |
| PostgreSQL | server killed | Search completed | 2,000 | missed |
| H2 | server killed | Search failed | 1,049 | – |

- **What the user can see:** The message and the report give the number of people searched. The report also gives the number of records in the database, but nothing points out that the two differ. A refused connection is written to the application log; a failed query is not. In a second run without the window (5,000 people, table removed), the PDF report states "None of the records in the database resulted in an LR > 1" after 300 people.
- **Not tested:** SQL Server and Sybase.
- **Check:** `results/S2.txt`, `results/S2_window.txt`, `results/screens/`

### S1. The last column of a database with one row per person is not read

- **Place:** `JDBCReader.java`, `readSampleFromSingleRow`, line 298: `while (idx < resultSet.getMetaData().getColumnCount())`. Columns are numbered from 1, so `<=` is needed. Since 2016-09-23.
- **When:** The query returns one row per person and the last column holds an allele. The form is detected and accepted by the program; for database queries the manual describes only the form with one row per locus, which is not affected.
- **Effect:** The second allele of the last locus is lost and the person is treated as homozygous there, without a message. The program's own validation test passes, because its databases have four columns per locus and the last always holds `NULL`. With two columns per locus and the same people, LRs of the expected candidates change: 2,906,200 → 50,779; 1.28e17 → 8.89e16; 204,610 → 151,331. One of four is unchanged.
- **Check:** `results/S1.txt`

### S3. A pause of 30 seconds ends the search of a database file

- **Place:** `CodisSampleIterator.java`, line 95, which reads all database files (CODIS and other CSV files). A watchdog discards the remaining records when none was requested for 30 seconds. Since 2018-03-09.
- **Effect:** With a pause of 31 seconds after person 5, the reader delivers 5 of 200 and reports no exclusion; with 20 seconds, all 200. The search treats this like the end of the file.
- **When:** One comparison would have to take 30 seconds. The heaviest setting we timed (12 alleles at 15 loci, four unknown contributors, two processor cores) took 7 seconds; this was measured once and is not part of the checks. Suspending the computer could have the same effect; we did not test it.
- **Check:** `results/S3.txt`

### S5. Non-contributors are lost when search criteria are loaded

- **Place:** `JsonReader.java` and `SmartRankImportFileReader.java` do not read the element `NonContributors`, which `SearchCriteriaWriter.java` writes. The element has been part of the file format since 2016-09-23.
- **When:** Any criteria file, including those read in batch mode; θ > 0 and a known person who contributes under neither hypothesis.
- **Effect:** The person no longer counts in the θ correction. One locus, θ = 0.03, victim and suspect with the same rare genotype: LR 87.6 → 203. The second value was calculated by leaving the person out, as the reader does.
- **What the user can see:** The person is missing from the known profiles after loading.
- **Check:** `results/S5.txt`

### S4. Loading a log file puts θ in the place of the drop-in probability

- **Place:** `SmartRankLogfileReader.java`, lines 145–146: the line "Theta" is stored in `_dropin`. Since 2016-09-23.
- **Effect:** A log with drop-in 0.05 and θ 0.01 is read as drop-in 0.01 and no θ. The LR threshold and the frequency of rare alleles are not read either.
- **When:** The program recognises its log files as search criteria. We did not find this use in the manual.
- **Check:** `results/S4.txt`

## SmartRank and LRmix Studio

### B1. Different genotypes are taken for the same one

- **Place:** `Locus.java`, `equals`: only hash codes are compared (SmartRank line 132, LRmix Studio line 121). SmartRank since 2016-09-23. `LocusProbabilityJob.java` of both programs stores and reuses the results for replicates by this comparison. `NonContributorTest.java` of LRmix Studio (lines 51, 114, 133, 140) uses the hash code itself as the key for random profiles; correcting `equals` would not correct this.
- **When:** For example 13, 15 and 12, 25 at one locus. Many other pairs share a hash code, among them pairs with single-digit alleles and microvariants.
- **Effect on replicates:** Replicates 13, 15 and 12, 25, reference 13, 15. The correct LR is 35.4 (calculated with 12, 24 in place of 12, 25; all alleles have the same frequency here). Both programs give 220 in this order and 1.2e-12 in the other.
- **How often, replicates:** No such pair in 80,000 simulated two-person stains with drop-out. The effect is large, the event rare.
- **How often, non-contributor test:** We replayed its rule for stored values with the program's own functions, 20 simulated cases with 1,000 random profiles at 23 loci. The profiles are random and the numbers change from run to run. In the run stored here, 30 to 93 profiles in 1,000 received a value that belongs to another genotype, and the 1%, 50% and 99% points moved by at most 0.5 on the log10 scale. The values of single random profiles changed by up to 6 on this scale.
- **Check:** `results/B1.txt`, `results/B1_frequency.txt`

## LRmix Studio

### L1. Peak heights are read as alleles

- **Place:** `CSVReader.java`, lines 150–157, drops empty cells; `SampleReader.java`, `readLRMixFile`, lines 368–370, then finds the column name by position.
- **When:** All allele columns stand before all height columns and loci differ in the number of alleles, as in the example files of EuroForMix. Files with alternating columns, or without heights, are read correctly. Heights are supported since version 2.1.0; we found no statement on the order of columns.
- **Effect:** EuroForMix example stain, log10 LR of the two true contributors: 11.41 → 3.68 and 0.32 → −17.67.
- **What the user can see:** Values such as 900 stand among the alleles in the table and are listed as rare alleles in the log.
- **Check:** `results/L1.txt`

### L4. A restored session has other settings

- **Place:** `SessionData.java`, lines 438–440, writes two decimals; `ConfigurationData.java`, line 298, overwrites the frequency of rare alleles.
- **When:** The value has more than two decimals.
- **Effect:** θ 0.015 → 0.01, drop-in 0.005 → 0.01, frequency of rare alleles 0.0005 → 0.001. The last keeps its value if the same frequency file was last used with it on the same computer.
- **Visible failures:** A session with the relation uncle/nephew, or with an empty case number, cannot be restored. A relative whose name contains a space is lost.
- **Check:** `results/L4.txt`

### L3. The drop-in probability set for the drop-out estimate is not used

- **Place:** `DropoutEstimationJob.java`, line 162, uses the value of the hypothesis. The value set in the panel only switches drop-in on or off.
- **When:** The two values are equal unless the user changes the one in the panel.
- **Check:** `results/L3.txt`

### L2. One formula for cousins is twice too large

- **Place:** `CousinsGenotypeProbabilityCalculatorNoTheta.java`, line 119: `3p²/2` for a heterozygous relative and an unrelated homozygous genotype; `3p²/4` is right. The version with θ is correct.
- **Effect:** Small. The program's own output differs from the independent calculation (`results/formulas.txt`). The size for a whole profile was estimated with that calculation, not with the program: the LR falls by a median of 0.02 and at most 0.21 on the log10 scale in 20 simulated cases with 23 loci.
- **Check:** `results/L2.txt`, `results/formulas.txt`

## CaseSolver

### C2. A reference type looks rarer the more of it is missing

- **Place:** `calcRMP.R`, lines 51–54. A genotype that is not found is multiplied with the smallest allele frequency. Since 2019-01-02.
- **When:** A locus is empty, as in types extracted from partial stains. Also a single allele, or two alleles in descending order. The main import corrects these two; "Import Ref(s)" does not (`gui.R`, lines 2519–2553; read, not run).
- **Effect in the program's window:** Two single-source stains were imported. The type extracted from the partial one has no result at 6 of 16 loci. Its random match probability is shown as 8.67e-36; the value for the loci present is 1.66e-17. For comparison, the complete type of the other person has 1.33e-25: the partial type appears far rarer than a complete one.
- **Where it appears:** In the table "Calculate RMP" and in the report. The value for stains (RMNE) leaves out empty loci and is not affected, nor are the likelihood ratios.
- **Check:** `results/C2_window.txt`, `results/screens/casesolver_rmp.png`, `results/C2_C3.txt`

### C3. Pairs are missing in the table of concordant stains

- **Place:** `calcEvidConc.R`, line 77: `insInd[score2>score1] = insInd[,2:1]` replaces single elements, not rows. Since 2020-01-17.
- **Effect:** Five stains: the pair S2–S5, all of whose alleles agree in one direction, is not listed, and S1–S2 is listed twice. R prints a warning in the console.
- **Check:** `results/C2_C3.txt`

### C4. Identical references are not listed when they have 64 markers or more

- **Place:** `calcIBS.R`, line 46. The count of shared alleles is held in a type that ends at 127. Since 2019-01-02.
- **When:** The optional package bigmemory is installed and the panel is large, as with SNPs. Without the package the count is held in another type and the fault should not occur (read, not run).
- **Check:** `results/C4.txt`

### C1. Two different unknown people can become one

- **Place:** `getStructuredData.R`, lines 283–311: line 292 selects the matching stains, and line 297 gives them all the same label without comparing them with each other.
- **When:** Two stains differ at one locus, and a partial stain that has no result there fits both. The stains must share a minimum number of typed loci (the setting "Minimum loci for being SS match", 7 by default in the window; the check uses the function's own default of 10, and its stains share 11). The option "Sort by complexity" (off by default) puts partial stains first, which is the order that joins them.
- **Effect:** The number of unknown people depends on the order of the stains: in the order partial, A, B all three become "Unknown 1".
- **Check:** `results/C1.txt`

## What was found to be right

- The LR formulas of SmartRank agree with an independent enumeration in 6,000 random cases, those of LRmix Studio in 8,000, apart from L2. The cases have 3 to 5 alleles per locus, up to two unknown contributors, one or two replicates, θ, drop-out, drop-in and, for LRmix Studio, six relationships.
- CaseSolver sends the likelihood ratios to EuroForMix, which is treated in [efm-audit](https://github.com/hirokifukui/efm-audit).
