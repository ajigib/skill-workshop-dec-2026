# 🧬 Hands-on Session on Antimicrobial Resistance: Genomic Perspective

### Linking Resistance Genotype to Measured Phenotype in *Campylobacter jejuni*

**Instructor:** Anwesha · **Duration:** 180 minutes · **Platform:** Linux / macOS / WSL2 terminal

---

## 📋 Session Overview

This session examines two *Campylobacter jejuni* isolates that differ in a single resistance phenotype. Both were recovered by USDA-FSIS, both are deposited in GenBank, and both have published antimicrobial susceptibility testing (AST) results obtained by broth microdilution.

| | Isolate `cj_res` | Isolate `cj_sus` |
|---|---|---|
| **Strain** | FSIS1605594 | FSIS1605598 |
| **GenBank assembly** | `GCA_005281955.1` | `GCA_005282025.1` |
| **WGS prefix** | `AACMPN01` | `AACMPK01` |
| **BioSample** | SAMN04452140 | SAMN04452144 |
| **Pathogen Detection** | PDT000104912.2 | PDT000104916.2 |
| **Tetracycline MIC** | **> 64 mg/L → resistant** | 0.25 mg/L → susceptible |
| **All other agents** | susceptible | susceptible |

Because the two isolates belong to the same species, derive from the same surveillance programme and share all but one phenotype, the majority of the output produced by any screening tool will be identical between them. The analytical task is therefore to identify the small number of differences and to determine which of them accounts for the observed difference in tetracycline susceptibility.

> **The question that organises the analysis:** can the AST result be predicted from the assembly alone, and under what circumstances does that prediction fail?

Three properties of this dataset determine how the analysis proceeds:

1. **Measured MIC values are available**, so each genotype-based prediction can be classified as a true or false positive or negative rather than merely described.
2. **A phenotypically susceptible control is included**, which permits acquired resistance determinants to be distinguished from the intrinsic gene content carried by all *C. jejuni*.
3. **The tools will disagree with one another**, and each disagreement can be traced to an identifiable cause in the underlying database or algorithm.

---

## 🎯 Learning Objectives

On completion of this session, participants should be able to:

- Construct reproducible conda environments for AMR detection tools, and explain the practical reasons for isolating each tool in its own environment
- Retrieve genome assemblies from NCBI by accession using the Datasets API
- Execute **AMRFinderPlus**, **CARD RGI** and **ABRicate** against multiple reference databases
- Distinguish **acquired resistance genes** from **intrinsic efflux systems** and **chromosomal point-mutation targets**
- Evaluate genotype-based predictions against measured MICs using sensitivity, specificity, and the major/very major error classification
- Account for the assignment of different allele names to a single locus by different databases
- Assess the influence of database release date on the result obtained
- Interpret duplicated hits arising from redundancy in draft assemblies

---

## 📊 The Reference Phenotype (AST data)

The following AST results should be saved as `ast_phenotypes.tsv` in the working directory, where the comparison script in Exercise 4 will read them. MICs were determined by broth microdilution and interpreted against CLSI or NARMS breakpoints as indicated in the final column.

```
isolate	antibiotic	drug_class	mic_mg_L	mic_sign	phenotype	standard
cj_res	tetracycline	Tetracycline	64	>	resistant	CLSI
cj_res	azithromycin	Macrolide	0.06	==	susceptible	NARMS
cj_res	erythromycin	Macrolide	0.5	==	susceptible	CLSI
cj_res	telithromycin	Ketolide	1	==	susceptible	NARMS
cj_res	clindamycin	Lincosamide	0.25	==	susceptible	NARMS
cj_res	ciprofloxacin	Fluoroquinolone	0.12	==	susceptible	CLSI
cj_res	nalidixic acid	Quinolone	8	==	susceptible	NARMS
cj_res	gentamicin	Aminoglycoside	1	==	susceptible	NARMS
cj_res	florfenicol	Phenicol	1	==	susceptible	NARMS
cj_sus	tetracycline	Tetracycline	0.25	==	susceptible	CLSI
cj_sus	azithromycin	Macrolide	0.06	==	susceptible	NARMS
cj_sus	erythromycin	Macrolide	0.5	==	susceptible	CLSI
cj_sus	telithromycin	Ketolide	1	==	susceptible	NARMS
cj_sus	clindamycin	Lincosamide	0.12	==	susceptible	NARMS
cj_sus	ciprofloxacin	Fluoroquinolone	0.06	==	susceptible	CLSI
cj_sus	nalidixic acid	Quinolone	4	<=	susceptible	NARMS
cj_sus	gentamicin	Aminoglycoside	0.25	==	susceptible	NARMS
cj_sus	florfenicol	Phenicol	1	==	susceptible	NARMS
```

The two isolates differ in one respect only. The tetracycline MIC of `cj_res` exceeds 64 mg/L, while that of `cj_sus` is 0.25 mg/L — a difference of at least 256-fold, and the only transition across a clinical breakpoint in the entire panel.

⚠️ **The file must be tab-separated.** If the table is copied through a word processor or a text editor that substitutes spaces for tabs, the script will fail to parse it. Verify the separators with `cat -A ast_phenotypes.tsv | head -2`, which should display `^I` between adjacent fields.

---

## 🔧 Part 1: Environment Setup

### 1.1 Rationale for separate environments

The most direct approach is to install all tools into a single environment:

```bash
# Not recommended; see the explanation below
mamba create -y -n amr_all -c conda-forge -c bioconda \
  ncbi-amrfinderplus rgi abricate pandas matplotlib seaborn
```

On the system these commands were tested on (WSL2 Ubuntu, 8 cores, 4 GB RAM), this solve ran for **18 minutes without completing** and drove the instance into swap. The cause lies in the dependency structure rather than in any individual package: RGI pins a comparatively large and tightly constrained set of Python dependencies, and requiring the solver to reconcile those constraints simultaneously against the requirements of every other tool produces a search space that is expensive to resolve on a memory-limited system.

Installing each tool into its own environment avoids the problem entirely. The four environments below resolved in approximately **13 minutes in total**, and each can subsequently be upgraded or rebuilt without disturbing the others.

```bash
mamba create -y -n amrfinder -c conda-forge -c bioconda ncbi-amrfinderplus
mamba create -y -n rgi       -c conda-forge -c bioconda rgi
mamba create -y -n abricate  -c conda-forge -c bioconda abricate
mamba create -y -n amrviz    -c conda-forge -c bioconda pandas matplotlib seaborn openpyxl
```

Measured solve and install times were: `amrfinder` 1 min 42 s; `rgi` 4 min 20 s; `abricate` 4 min 44 s; `amrviz` 2 min 14 s. Where `mamba` is unavailable, `conda create` may be substituted, although resolution will be slower.

The installation should be verified before proceeding:

```bash
conda run -n amrfinder amrfinder --version   # 4.2.22
conda run -n rgi       rgi main --version    # 6.0.8
conda run -n abricate  abricate --version    # abricate 1.4.0
```

### 1.2 Working directories

```bash
mkdir -p ~/cj_amr/{genomes,db,results/{amrfinder,rgi,abricate},comparison}
cd ~/cj_amr
find ~/cj_amr -type d | sort
```

Results from each tool are kept in separate subdirectories. This separation is not merely tidiness: the three tools produce files with overlapping naming conventions, and the comparison script in Exercise 4 locates input files by directory.

---

## 📥 Part 2: Retrieval of the Genome Assemblies

Genomes are obtained through the NCBI **Datasets API**, which accepts an assembly accession directly. This is preferable to constructing an FTP path manually, since FTP directory structures incorporate the assembly name as well as the accession and are therefore error-prone to assemble by hand.

```bash
cd ~/cj_amr
mkdir -p raw_dl && cd raw_dl

for ACC in GCA_005281955.1 GCA_005282025.1; do
  echo "Downloading $ACC ..."
  curl -sSL -o "$ACC.zip" \
    "https://api.ncbi.nlm.nih.gov/datasets/v2/genome/accession/$ACC/download?include_annotation_type=GENOME_FASTA"
  python3 -c "import zipfile,sys; zipfile.ZipFile(sys.argv[1]).extractall(sys.argv[2])" "$ACC.zip" "$ACC"
done
```

> 💡 The archive is extracted using Python's `zipfile` module rather than `unzip`, because `unzip` is not present on a default Ubuntu WSL image whereas Python is. Where `unzip` is preferred, it may be installed with `sudo apt install unzip`.

The assemblies are then copied to short, descriptive filenames. All subsequent commands and every output label derive from these names, so the mapping between filename and isolate must be correct:

```bash
cd ~/cj_amr
cp raw_dl/GCA_005281955.1/ncbi_dataset/data/GCA_005281955.1/*.fna genomes/cj_res.fna
cp raw_dl/GCA_005282025.1/ncbi_dataset/data/GCA_005282025.1/*.fna genomes/cj_sus.fna
```

### 2.1 Inspection of the assemblies

```bash
cd ~/cj_amr/genomes
for f in cj_res.fna cj_sus.fna; do
  printf "%s\tcontigs=%s\tbp=%s\n" "$f" \
    "$(grep -c '>' $f)" \
    "$(grep -v '>' $f | tr -d '\n' | wc -c)"
done
head -1 cj_res.fna
```

**Expected output:**

```
cj_res.fna	contigs=25	bp=1762663
cj_sus.fna	contigs=31	bp=1828486
>AACMPN010000001.1 Campylobacter jejuni strain FSIS1605594 SAMN04452140-rid4414393.denovo.01, whole genome shotgun sequence
```

Both assemblies are approximately 1.8 Mb distributed across 25 to 31 contigs, which is consistent with a short-read draft assembly of this species. *C. jejuni* possesses a compact genome of roughly 1.6 to 1.9 Mb; the NCTC 11168 reference is 1.64 Mb.

The strain identifier in the FASTA header should be checked against the intended isolate before proceeding. The file `cj_res.fna` must correspond to strain **FSIS1605594**, carrying the WGS prefix **AACMPN**. An error at this step would invert every subsequent conclusion, and would not necessarily be obvious from the results.

---

## 🧪 Exercise 1: AMRFinderPlus

AMRFinderPlus is the curated AMR detection tool maintained by NCBI. It compares translated and nucleotide sequences against the NCBI Reference Gene Catalog using a curated, per-gene set of thresholds rather than a single global identity cutoff.

The `--organism` argument is of particular importance in this analysis. When a recognised organism is supplied, AMRFinderPlus performs an additional screen for **point mutations** at chromosomal loci known to confer resistance in that organism. This capability is essential in *Campylobacter*, where fluoroquinolone and macrolide resistance arise predominantly through chromosomal mutation rather than through acquisition of a resistance gene. A screen that detects only acquired genes would therefore be systematically blind to the two most clinically significant resistance mechanisms in this genus.

### 1.1 Updating the reference database

```bash
conda activate amrfinder
amrfinder --update
```

This step should be performed before any analysis. Exercise 3 demonstrates a specific instance in which the age of the reference database alters the result obtained from an otherwise identical input.

### 1.2 Analysis of both isolates

```bash
cd ~/cj_amr
for ISO in cj_res cj_sus; do
  amrfinder \
    --nucleotide genomes/${ISO}.fna \
    --organism Campylobacter \
    --plus \
    --name ${ISO} \
    --threads 4 \
    --output results/amrfinder/${ISO}_amrfinder.tsv
done
```

Execution requires approximately **seven seconds per genome**. The `--plus` flag extends the search beyond antimicrobial resistance to include stress-response, metal-tolerance and virulence elements; the consequences of this for interpretation are addressed later in the tutorial. The `--name` flag labels each output row with the isolate identifier, which permits the two result files to be concatenated without ambiguity.

### 1.3 Examination of the results

```bash
cut -f1,7,10,11,12,13,17,18 results/amrfinder/cj_res_amrfinder.tsv | column -t -s$'\t'
```

**Expected result — `cj_res` (5 rows):**

| Name | Element symbol | Type | Subtype | Class | Subclass | %Cov | %Id |
|---|---|---|---|---|---|---|---|
| cj_res | blaOXA-461 | AMR | AMR | BETA-LACTAM | BETA-LACTAM | 100.00 | 100.00 |
| cj_res | tet(O) | AMR | AMR | TETRACYCLINE | TETRACYCLINE | 100.00 | 99.84 |
| cj_res | arsP | STRESS | METAL | ARSENIC | ORGANOARSENIC | 100.00 | 95.24 |
| cj_res | tet(O) | AMR | AMR | TETRACYCLINE | TETRACYCLINE | 100.00 | 99.84 |
| cj_res | blaOXA-461 | AMR | AMR | BETA-LACTAM | BETA-LACTAM | 100.00 | 100.00 |

**Expected result — `cj_sus` (3 rows):**

| Name | Element symbol | Type | Subtype | Class | Subclass | %Cov | %Id |
|---|---|---|---|---|---|---|---|
| cj_sus | arsP | STRESS | METAL | ARSENIC | ORGANOARSENIC | 100.00 | 95.86 |
| cj_sus | blaOXA-193 | AMR | AMR | BETA-LACTAM | BETA-LACTAM | 100.00 | 100.00 |
| cj_sus | blaOXA-193 | AMR | AMR | BETA-LACTAM | BETA-LACTAM | 100.00 | 100.00 |

These two tables should be compared against the AST table before proceeding. Three observations follow from them.

**First, `tet(O)` is present in `cj_res` and absent from `cj_sus`.** This single gene accounts for the entire phenotypic difference between the two isolates. `tet(O)` encodes a ribosomal protection protein, which confers tetracycline resistance by a mechanism distinct from efflux: the protein binds the ribosome and promotes release of tetracycline from its binding site, permitting translation to continue in the presence of the drug. The gene is typically plasmid-borne or associated with mobile elements in *Campylobacter*, which is consistent with its presence in one isolate and absence from the other.

**Second, no rows of type `POINT` are reported for either isolate.** Because `--organism Campylobacter` was supplied, AMRFinderPlus screened the chromosomal loci associated with resistance in this genus, including the `gyrA` T86I substitution responsible for fluoroquinolone resistance and the 23S rRNA A2075G substitution responsible for macrolide resistance. Neither was detected. Both isolates are phenotypically susceptible to ciprofloxacin, nalidixic acid and the macrolides, so the absence of these mutations is itself an informative and concordant result rather than an absence of data.

**Third, a `blaOXA` gene is present in both isolates, yet neither is reported as β-lactam resistant.** The OXA-61 family of class D β-lactamases is near-ubiquitous in *C. jejuni*. No β-lactam agent was included in the AST panel, so no phenotypic comparison is possible for this gene and it remains unscored throughout the analysis. The general principle applies broadly: the presence of a β-lactamase gene is not equivalent to resistance to any particular β-lactam agent, since the spectrum of hydrolytic activity varies substantially between enzymes within a family.

Hits may be summarised by antimicrobial class as follows:

```bash
awk -F'\t' 'NR==1{for(i=1;i<=NF;i++) if($i=="Class") c=i} NR>1 && c{print $c}' \
  results/amrfinder/cj_res_amrfinder.tsv | sort | uniq -c | sort -rn
```

---

## 🧪 Exercise 2: CARD RGI

The Resistance Gene Identifier (RGI) screens genomes against the Comprehensive Antibiotic Resistance Database (CARD). Its approach differs from that of AMRFinderPlus in two respects. Open reading frames are first predicted with Prodigal and the resulting protein sequences are then matched against CARD models, so detection depends on successful gene prediction. In addition, CARD includes intrinsic resistance determinants and efflux systems alongside acquired genes, which materially affects interpretation.

Each hit is assigned to one of three stringency categories:

| Cut_Off | Definition |
|---|---|
| **Perfect** | An exact match to a curated reference sequence across its full length |
| **Strict** | A match exceeding CARD's curated, model-specific bitscore cutoff, but not identical to the reference |
| **Loose** | A match falling below the curated cutoff; these are homologues of varying relevance and require manual assessment |

### 2.1 Local installation of the CARD database

```bash
conda activate rgi
cd ~/cj_amr

wget -q -O db/card.tar.bz2 https://card.mcmaster.ca/latest/data
tar -xjf db/card.tar.bz2 -C db ./card.json
rm db/card.tar.bz2

rgi load --card_json db/card.json --local
rgi database --version --local      # 4.0.2
```

The `--local` flag causes the database to be written into the working directory rather than into the conda environment itself. This has two advantages: the analysis directory becomes self-contained and therefore portable, and the installation succeeds without write permission to the environment, which is frequently the situation on shared or managed systems.

### 2.2 Execution

```bash
for ISO in cj_res cj_sus; do
  rgi main \
    --input_sequence genomes/${ISO}.fna \
    --output_file results/rgi/${ISO}_rgi \
    --input_type contig \
    --local --clean \
    -n 4 \
    --include_loose
done
```

⚠️ **Note on argument naming.** In RGI 6.0.8 the number of threads is specified with `-n` or `--threads`. The BLAST-style `--num_threads`, which users familiar with other tools frequently attempt first, is not accepted and produces the error `rgi main: error: unrecognized arguments: --num_threads 4`. The arguments accepted by a given release may be confirmed with `rgi main -h`.

### 2.3 Distribution of hits across stringency categories

```bash
cut -f6 results/rgi/cj_res_rgi.txt | tail -n +2 | sort | uniq -c | sort -rn
```

**Expected output:**

```
   1438 Loose
      5 Strict
      2 Perfect
```

Approximately 99.5% of the output falls into the Loose category. When `--include_loose` is supplied, RGI reports around 1,445 rows for a genome of 1.8 Mb, the overwhelming majority of which represent general sequence homology rather than resistance determinants. Many Loose hits correspond to housekeeping genes bearing distant similarity to a resistance model, and reporting them as resistance findings would be incorrect.

For routine analysis, `--include_loose` should be omitted. It is enabled here so that the ratio between curated and uncurated hits can be observed directly, since this ratio is not apparent from filtered output.

The curated hits are extracted as follows:

```bash
awk -F'\t' 'NR>1 && $6!="Loose" {print $6"\t"$9"\t"$10"\t"$15}' \
  results/rgi/cj_res_rgi.txt | column -t -s$'\t'
```

**Expected result — `cj_res`, Perfect and Strict hits:**

| Cut_Off | Best_Hit_ARO | %Identity | Drug Class |
|---|---|---|---|
| Strict | cmeR | 99.52 | macrolide; fluoroquinolone; cephalosporin; fusidane |
| Strict | cmeA | 96.19 | macrolide; fluoroquinolone; cephalosporin; fusidane |
| Strict | cmeC | 98.78 | macrolide; fluoroquinolone; cephalosporin; fusidane |
| Perfect | OXA-461 | 100.00 | penicillin beta-lactam |
| Strict | tet(O) | 99.84 | tetracycline |
| Strict | tet(O) | 99.84 | tetracycline |
| Perfect | OXA-461 | 100.00 | penicillin beta-lactam |

The corresponding result for `cj_sus` is identical except that both `tet(O)` rows are absent and OXA-193 appears in place of OXA-461.

Three determinants appear here that AMRFinderPlus did not report: `cmeA`, `cmeC` and `cmeR`. These are components of the CmeABC multidrug efflux system — respectively the periplasmic fusion protein, the outer membrane channel, and the transcriptional repressor that regulates the operon. They are present in **both** isolates. The significance of this observation is evaluated quantitatively in Exercise 4.

---

## 🧪 Exercise 3: ABRicate and Multi-Database Screening

ABRicate performs a single, well-defined operation: it aligns assembled contigs against a bundled nucleotide database using BLAST and reports hits exceeding specified coverage and identity thresholds. It performs neither open reading frame prediction nor point-mutation detection, and consequently cannot identify resistance conferred by chromosomal substitution. Its utility in this session lies in the ease with which several databases may be compared against identical input.

```bash
conda activate abricate
abricate --list
```

**Expected output (ABRicate 1.4.0):**

| DATABASE | SEQUENCES | TYPE | DATE |
|---|---|---|---|
| ncbi | 8232 | nucl | 2026-Apr-03 |
| card | 6052 | nucl | 2026-Apr-03 |
| resfinder | 3206 | nucl | 2026-Apr-03 |
| argannot | 2224 | nucl | 2026-Apr-03 |
| megares | 6635 | nucl | 2026-Apr-03 |
| vfdb | 4592 | nucl | 2026-Apr-03 |

The date reported in the final column should be noted. These databases were frozen at the time the ABRicate package was built and are not updated by the tool. The AMRFinderPlus database updated in Exercise 1 carries the version identifier `2026-10-29.1`. The two sources therefore differ by approximately seven months, and the consequences of that difference are examined in Section 3.1.

```bash
cd ~/cj_amr
for ISO in cj_res cj_sus; do
  for DB in ncbi card resfinder argannot megares vfdb; do
    abricate --db $DB --minid 80 --mincov 60 --quiet \
      genomes/${ISO}.fna > results/abricate/${ISO}_${DB}.tab
    echo "$ISO $DB: $(( $(wc -l < results/abricate/${ISO}_${DB}.tab) - 1 )) hits"
  done
done
```

**Expected hit counts:**

| Database | cj_res | cj_sus |
|---|---|---|
| ncbi | 4 | 2 |
| card | 8 | 6 |
| resfinder | 4 | 2 |
| argannot | 4 | 2 |
| megares | 11 | 9 |
| vfdb (virulence) | 89 | 109 |

Two features of this table merit attention. The total number of hits varies by nearly threefold between databases, reflecting differences in scope and curation policy rather than differences in the genomes. MEGARes, for example, includes efflux and regulatory components that ResFinder excludes by design. Nevertheless, every AMR database returns **exactly two additional hits for `cj_res`**, corresponding to the two `tet(O)` copies. The databases disagree considerably on the absolute content of each genome while agreeing precisely on the difference between them.

A cross-isolate summary may be generated in a single command:

```bash
abricate --summary results/abricate/*_resfinder.tab
```

```
#FILE                                   NUM_FOUND  blaOXA-193_1    tet(O)_1
results/abricate/cj_res_resfinder.tab   2          100.00;100.00   100.00;100.00
results/abricate/cj_sus_resfinder.tab   1          100.00;100.00   .
```

In this output, the notation `100.00;100.00` indicates that **two copies** of the gene were detected, each at 100% coverage. A single value would indicate a single copy, and a full stop indicates absence.

### 3.1 Allele nomenclature across databases

The β-lactamase call may be extracted from each database in turn:

```bash
cd ~/cj_amr/results/abricate
for i in cj_res cj_sus; do
  for d in resfinder argannot card ncbi; do
    awk -F'\t' -v D="$d" -v I="$i" \
      'NR>1 && tolower($6) ~ /oxa/ {print I"\t"D"\t"$6"\t"$11"% id"}' ${i}_${d}.tab | head -1
  done
done
```

**Expected result:**

| Isolate | Database | Gene reported | % identity |
|---|---|---|---|
| cj_res | ABRicate–resfinder | `blaOXA-193_1` | 99.61 |
| cj_res | ABRicate–argannot | `(Bla)blaOXA-61` | 99.61 |
| cj_res | ABRicate–card | `OXA-605` | 99.63 |
| cj_res | ABRicate–ncbi | `blaOXA-605` | 99.63 |
| cj_res | **AMRFinderPlus** | **`blaOXA-461`** | **100.00** |

A single locus is therefore assigned five different names, and four of the five assignments are inexact matches.

This does not indicate malfunction in any of the tools. The OXA-61 family is large and its members are highly similar in sequence; each database contains a different subset of the named alleles and reports the closest match available within that subset. A database that does not contain the allele actually present will report the nearest alternative, together with an identity value below 100% that correctly signals the imperfect match.

The final row explains the mechanism. AMRFinderPlus reports 100.00% identity because its database was updated during Exercise 1 and contains the exact allele present in this genome. The ABRicate NCBI database — derived from the same source organisation — is approximately seven months old, does not contain `blaOXA-461`, and therefore reports `blaOXA-605` at 99.63% identity.

Two tools drawing on the same data provider thus return different allele assignments for identical input, and the difference is attributable entirely to database release date. This is the practical consequence of omitting `amrfinder --update`, and it illustrates why the database version, and not merely the software version, must be recorded alongside any result.

---

## 📊 Exercise 4: Comparison of Genotype with Phenotype

The predictions are now evaluated against the measured MICs. Copy [`compare_results.py`](compare_results.py) and [`ast_phenotypes.tsv`](ast_phenotypes.tsv) from this repository into `~/cj_amr`, then run:

```bash
cd ~/cj_amr
conda activate amrviz
python compare_results.py
```

The script performs four operations. It harmonises gene names across tools so that allele-level differences do not register as disagreements; it applies quality-control thresholds of ≥90% identity and ≥80% coverage, admitting only Perfect and Strict hits from RGI; it converts each tool's drug-class annotations into a resistant or susceptible call for each antibiotic in the panel; and it compares those calls against the AST table.

### 4.1 Determinants passing quality control

```
[cj_res]
  AMRFinderPlus        blaOXA-461, tet(O)
  RGI                  OXA-461, cmeA, cmeC, cmeR, tet(O)
  ABRicate-ncbi        blaOXA-605, tet(O)
  ABRicate-card        OXA-605, cmeA, cmeB, cmeC, cmeR, tet(O)
  ABRicate-resfinder   blaOXA-193_1, tet(O)_1
  ABRicate-argannot    (Bla)blaOXA-61, (Tet)tetO
  ABRicate-megares     CMEA, CMEB, CMEC, CMED, CMEE, CMEF, CMER, OXA, TETO

[cj_sus]
  (identical, with every tet(O)/TETO/tetO entry absent)
```

### 4.2 Results collapsed to gene families

Mapping allele names onto their underlying loci produces a database-independent view of the same data:

| Gene family | cj_res (7 tools) | cj_sus (7 tools) |
|---|---|---|
| **tet(O) ribosomal protection** | **7 / 7 detected** | **0 / 7 detected** |
| blaOXA (class D β-lactamase) | 7 / 7 | 7 / 7 |
| CmeABC–CmeR efflux (intrinsic) | 3 / 7 | 3 / 7 |
| CmeDEF efflux (intrinsic) | 1 / 7 | 1 / 7 |

Agreement on the determinant responsible for the phenotype is unanimous. The apparent disagreement between tools concerns only intrinsic genes, which some databases include and others deliberately exclude.

![Resistance determinants detected by each tool](figures/gene_presence_heatmap.png)

*Each column represents one isolate–tool combination and each row one harmonised determinant. The top row shows `tet(O)` detected by all seven combinations in `cj_res` and by none in `cj_sus`. The `oxa-*` rows beneath represent a single locus recorded under five different names. The `cme*` rows are intrinsic efflux components present in both isolates.*

### 4.3 Predictions scored against the measured MICs

| Tool | TP | TN | Major errors (FP) | Very major errors (FN) | Sensitivity | Specificity | Agreement |
|---|---|---|---|---|---|---|---|
| **AMRFinderPlus** | 1 | 17 | 0 | 0 | 1.00 | 1.00 | **100.0%** |
| **ABRicate–resfinder** | 1 | 17 | 0 | 0 | 1.00 | 1.00 | **100.0%** |
| **RGI (naive class rule)** | 1 | 7 | **10** | 0 | 1.00 | 0.41 | **44.4%** |

The terminology follows standard diagnostic convention. A **major error** is a false resistant call, in which a susceptible isolate is predicted to be resistant. A **very major error** is a false susceptible call, in which a resistant isolate is predicted to be susceptible; this is the more serious category, because it may result in the administration of an ineffective agent.

All three tools correctly identify tetracycline resistance in `cj_res` and correctly classify `cj_sus` as susceptible to every agent tested. However, applying a naive interpretation rule to RGI output generates ten major errors, predicting macrolide and fluoroquinolone resistance in both isolates, including the fully susceptible control.

![Observed AST compared with genotype-predicted phenotype](figures/concordance_heatmap.png)

*Each row represents one isolate–antibiotic combination. The `observed` column records the measured AST result and the remaining columns the predictions of each tool. Cells shown in red in a prediction column where the observed column is green correspond to major errors.*

### 4.4 Analysis of the discordant RGI calls

All ten false positive calls derive from three genes: `cmeA`, `cmeC` and `cmeR`. CARD annotates the CmeABC efflux system with the antimicrobial classes it is capable of exporting, namely macrolides, fluoroquinolones, cephalosporins and fusidanes. The interpretation rule applied here — that a gene annotated with a given drug class implies resistance to that class — therefore produces a positive call for every *C. jejuni* genome, because **CmeABC is intrinsic to the species** and is present in essentially all isolates.

The deficiency lies in the interpretation rule rather than in RGI or in CARD. The CARD annotation is biologically accurate: CmeABC does export macrolides. Expression at wild-type levels, however, does not raise the MIC above the clinical breakpoint. Over-expression does, and this typically arises through mutation of the `cmeR` repressor, which is precisely why CARD includes the regulator as a tracked component of the system.

AMRFinderPlus and ResFinder achieved 100% agreement in this comparison largely because they report acquired determinants and exclude intrinsic efflux systems by design. This makes them appropriate defaults for surveillance reporting, where false resistant calls carry a substantial cost. The same design decision renders them insensitive to resistance mediated by efflux over-expression, a mechanism that RGI will at least bring to the analyst's attention. Neither behaviour is correct in all circumstances, and the appropriate choice depends on whether the objective is routine reporting or mechanistic investigation.

The susceptible control is what permits this diagnosis to be made. Had only `cj_res` been analysed, there would have been no means of establishing that the `cmeABC` hits were uninformative; in isolation they would have appeared to corroborate the resistance phenotype.

### 4.5 Output files

```
comparison/
├── all_hits_long.tsv            every hit from every tool, harmonised
├── gene_presence_matrix.tsv     determinant × (isolate | tool)
├── family_presence_matrix.tsv   collapsed to gene families
├── genotype_vs_phenotype.tsv    predicted versus observed, per isolate × drug
├── concordance_by_tool.tsv      TP/TN/FP/FN, sensitivity, specificity
├── gene_presence_heatmap.png
├── concordance_heatmap.png
├── AMR_comparison.xlsx
└── SUMMARY_REPORT.txt
```

---

## 🔍 Duplicate Hits and `--plus` Output

### Duplicated gene calls in `cj_res`

Both `tet(O)` and `blaOXA` are reported twice by every tool applied to `cj_res`. Before concluding that the isolate carries two copies of each, the structure of the assembly should be examined:

```bash
cd ~/cj_amr
python3 - <<'PY'
seqs, n = {}, None
for line in open("genomes/cj_res.fna"):
    line = line.strip()
    if line.startswith(">"):
        n = line[1:].split()[0]; seqs[n] = []
    else:
        seqs[n].append(line)
seqs = {k: "".join(v) for k, v in seqs.items()}
rc = lambda s: s[::-1].translate(str.maketrans("ACGTN", "TGCAN"))

c8, c24, c25 = seqs["AACMPN010000008.1"], seqs["AACMPN010000024.1"], seqs["AACMPN010000025.1"]
print("contig lengths:", len(c8), len(c24), len(c25))
print("contig 25 contained in contig 8 (revcomp):", rc(c25) in c8)
print("tet(O) sequences identical:", c8[92839:94759] == c24[23310:25230])
print("flanking 4 kb identical:", c8[-4000:] == c24[-4000:])
PY
```

**Expected output:**

```
contig lengths: 95312 25784 20306
contig 25 contained in contig 8 (revcomp): True
tet(O) sequences identical: True
flanking 4 kb identical: False
```

Two superficially similar observations have different explanations.

**The duplicated `blaOXA` call is an assembly artefact.** Contig 25, of 20,306 bp, is contained in its entirety within contig 8, of 95,312 bp, in reverse-complement orientation. This represents redundancy within the draft assembly, and the two `blaOXA` hits correspond to a single locus reported twice.

**The duplicated `tet(O)` call is unresolved.** The two gene sequences of 1,920 bp are identical, but their flanking regions are not. This pattern is consistent with either a genuine second copy situated in a different genomic context, such as a mobile element present at two sites, or an assembly break occurring within a repeated region. Short-read data cannot distinguish between these possibilities; resolution requires long-read sequencing.

The distinction has practical consequences, since `tet(O)` copy number correlates with tetracycline MIC and the MIC of this isolate exceeds 64 mg/L, at the upper end of the observed range. The appropriate report is therefore "`tet(O)` detected, copy number unresolved in this draft assembly", rather than an assertion of either value.

### Interpretation of the `arsP` call

Both isolates carry `arsP`, which AMRFinderPlus reports under the classification `STRESS / METAL / ARSENIC` and which appears only because `--plus` was supplied. The gene encodes an organoarsenic efflux permease belonging to the arsenic-resistance operon commonly found in *Campylobacter* isolates of poultry origin, a distribution attributable to the historical use of roxarsone as a feed additive.

`arsP` is not an antimicrobial resistance determinant, and its inclusion in an AMR profile would constitute a reporting error. Output generated with `--plus` must therefore always be filtered on the `Type` column before any resistance summary is produced from it.

---

## 💭 Discussion Questions

1. **Prediction from a single determinant.** `tet(O)` is the only acquired resistance difference between the two isolates and corresponds to a MIC difference of at least 256-fold. With what degree of confidence could the tetracycline MIC of a third isolate be predicted from the presence of `tet(O)` alone? What observations would reduce that confidence?

2. **Intrinsic versus acquired determinants.** Had only `cj_res` been analysed, by what reasoning could `cmeABC` have been excluded as a contributor to its resistance profile? What additional data would have been required?

3. **Classification of errors.** The table in Section 4.3 distinguishes major errors from very major errors. Which category is of greater concern in a clinical laboratory, and why does genotype-based prediction tend to produce an asymmetric distribution between the two?

4. **Interpretation of negative findings.** Neither isolate carries the `gyrA` T86I substitution, and both are susceptible to ciprofloxacin. What weight should be assigned to a negative genotypic result when therapy is being considered? Does the answer depend on whether the assembly comprises 25 contigs or a single closed chromosome?

5. **Database currency.** AMRFinderPlus reported `blaOXA-461` at 100% identity, whereas a database seven months older reported `blaOXA-605` at 99.63%. Describe a scenario in which this difference would alter a clinical or surveillance decision.

6. **Nomenclature.** The same locus is designated `blaOXA-461`, `blaOXA-605`, `blaOXA-193` and `blaOXA-61` depending on the database consulted. How should such a locus be recorded in a surveillance report so that results remain comparable between laboratories and across successive years?

7. **Selection of tools.** On the basis of the concordance measured in Section 4.3, justify a choice of tool for (a) a national surveillance pipeline processing 10,000 genomes annually, and (b) a research project characterising a novel resistance mechanism. Consider whether the same tool is appropriate for both applications.

---

## 🎓 Optional Exercises

**Exercise A — Comparison of virulence gene content.** VFDB returned 109 hits for `cj_sus` and 89 for `cj_res`. Determine which factors differ between the isolates and assess whether the difference is biological or an artefact of assembly fragmentation:

```bash
cd ~/cj_amr/results/abricate
cut -f6 cj_res_vfdb.tab | tail -n +2 | sort -u > /tmp/res_vf.txt
cut -f6 cj_sus_vfdb.tab | tail -n +2 | sort -u > /tmp/sus_vf.txt
comm -3 /tmp/res_vf.txt /tmp/sus_vf.txt
```

The capsular polysaccharide and flagellar glycosylation loci warrant particular attention, as both are hypervariable in *C. jejuni* and are prone to fragmentation in short-read assemblies.

**Exercise B — Effect of detection thresholds.** Repeat the ABRicate screen with `--minid 60 --mincov 40`. Record the change in hit count and determine whether any resistance call is altered. This provides a direct analogue of RGI's Loose tier within a tool that applies a single global threshold.

**Exercise C — Resolution of `tet(O)` copy number.** Design an experiment to establish the copy number. Specify the data to be generated and the result that would distinguish one copy from two.

**Exercise D — Limits of detection.** Identify a published erythromycin-resistant *C. jejuni* isolate, apply the same pipeline, and determine whether the 23S rRNA A2075G substitution is detected by each tool. Account for the result obtained with ABRicate by reference to the description of its method in Exercise 3.

**Exercise E — Phylogenetic context.** Determine the multilocus sequence type of both isolates and assess whether they are clonally related. Consider how this affects the interpretation of their shared `blaOXA` and `cmeABC` content.

---

## ✅ Summary of Recommended Practice

**Recommended**

- Include a phenotypically susceptible control whenever a resistance genotype is to be interpreted
- Update reference databases before analysis, and record the **database version** alongside the software version in all results
- Distinguish acquired genes, intrinsic efflux systems and point mutations before predicting phenotype
- Report gene families alongside allele designations, so that results remain interpretable as database nomenclature changes
- Examine contig containment before reporting gene copy number from a draft assembly
- Filter `--plus` output on the `Type` column before producing any resistance summary

**To be avoided**

- Equating the presence of a gene annotated with a given drug class with resistance to that class
- Reporting copy number from short-read assemblies without first assessing assembly redundancy
- Relying on a single database for allele-level nomenclature
- Assuming that two tools citing the same source database will agree, without verifying their respective release dates
- Including intrinsic efflux components in a clinical resistance report
- Treating a negative genotypic result as evidence of susceptibility

**Reproducibility record**

The following parameters should accompany any AMR analysis. The values recorded during preparation of this session are given for reference.

| Parameter | Value |
|---|---|
| Tool versions | AMRFinderPlus 4.2.22 · RGI 6.0.8 · ABRicate 1.4.0 |
| Database versions | AMRFinderPlus 2026-10-29.1 · CARD 4.0.2 · ABRicate databases 2026-Apr-03 |
| Quality-control thresholds | ≥90% identity, ≥80% coverage; RGI Perfect and Strict only |
| Assembly statistics | cj_res 25 contigs / 1.76 Mb · cj_sus 31 contigs / 1.83 Mb |
| Phenotype source | NARMS / CLSI broth microdilution MICs |

---

## 📚 Resources

**Databases** — [CARD](https://card.mcmaster.ca/) · [NCBI AMRFinderPlus](https://www.ncbi.nlm.nih.gov/pathogens/antimicrobial-resistance/AMRFinder/) · [ResFinder](https://genepi.food.dtu.dk/resfinder) · [VFDB](http://www.mgc.ac.cn/VFs/) · [NCBI Pathogen Detection](https://www.ncbi.nlm.nih.gov/pathogens/)

**Documentation** — [AMRFinderPlus wiki](https://github.com/ncbi/amr/wiki) · [RGI](https://github.com/arpcard/rgi) · [ABRicate](https://github.com/tseemann/abricate)

**Key publications**

- Feldgarden M. *et al.* AMRFinderPlus and the Reference Gene Catalog. *Sci Rep* (2021)
- Alcock B.P. *et al.* CARD 2023. *Nucleic Acids Res* (2023)
- Bortolaia V. *et al.* ResFinder 4.0. *J Antimicrob Chemother* (2020)
- Luangtongkum T. *et al.* Antibiotic resistance in *Campylobacter*. *Future Microbiol* (2009)

---

## 🎯 Session Summary

| Procedure | Result |
|---|---|
| Construction of four tool environments | Individual environments resolve; a combined solve does not complete on a memory-limited system |
| Retrieval of two matched genomes | Datasets API accepts accessions directly, avoiding manual FTP path construction |
| AMRFinderPlus with `--organism` | `tet(O)` present in `cj_res` only; no `gyrA` or 23S point mutations in either isolate |
| RGI across three stringency tiers | 99.5% of output is Loose; intrinsic `cmeABC` present in both isolates |
| Screening against six ABRicate databases | A single locus reported under five different allele designations |
| Scoring of predictions against MICs | 100% agreement for AMRFinderPlus and ResFinder; 44.4% for a naive rule applied to CARD output |

**Principal conclusions**

1. A single acquired gene, `tet(O)`, accounts for the entire phenotypic difference between these isolates. Genotype-based prediction is reliable for this mechanism.
2. Intrinsic genes are the principal source of false resistant calls. Inclusion of a susceptible control is the most economical means of identifying them.
3. Database release date is as consequential as database selection. Two tools drawing on the same provider disagreed because one was seven months out of date.
4. Draft assemblies conceal redundancy. Contig containment should be assessed before copy number is reported.
