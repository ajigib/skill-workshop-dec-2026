# 🧬 Hands-on Session on Antimicrobial Resistance: Genomic Perspective

### Linking Resistance Genotype to Measured Phenotype in *Campylobacter jejuni*

**Instructor:** Anwesha · **Duration:** 180 minutes · **Platform:** Linux / macOS / WSL2 terminal

---

## 📋 Session Overview

In this session you will analyse **two *Campylobacter jejuni* isolates that differ in exactly one resistance phenotype**. Both were isolated by USDA-FSIS and both have published antimicrobial susceptibility testing (AST) results.

| | Isolate `cj_res` | Isolate `cj_sus` |
|---|---|---|
| **Strain** | FSIS1605594 | FSIS1605598 |
| **GenBank assembly** | `GCA_005281955.1` | `GCA_005282025.1` |
| **WGS prefix** | `AACMPN01` | `AACMPK01` |
| **BioSample** | SAMN04452140 | SAMN04452144 |
| **Pathogen Detection** | PDT000104912.2 | PDT000104916.2 |
| **Tetracycline MIC** | **> 64 mg/L → resistant** | 0.25 mg/L → susceptible |
| **All other agents** | susceptible | susceptible |

Because the two isolates share a species, a source and nearly all of their phenotype, almost everything the tools report will be **identical between them**. The handful of differences is where the biology is. This is a much sharper teaching design than screening a single genome and reading off a gene list: you have a built-in negative control.

> **The central question of the session:** can we predict the AST result from the assembly alone, and where does that prediction break down?

### What makes this different from a standard gene-screening tutorial

1. You have **real MIC values**, so every prediction can be scored as true/false positive/negative.
2. You have a **matched susceptible control**, so you can separate *acquired* resistance from the *intrinsic* gene content every *C. jejuni* carries.
3. You will see tools **disagree**, and you will be able to work out exactly why.

---

## 🎯 Learning Objectives

By the end of this session you will be able to:

- Build reproducible conda environments for AMR tools, and explain why one environment per tool is the pragmatic choice
- Retrieve genome assemblies from NCBI by accession using the Datasets API
- Run **AMRFinderPlus**, **CARD RGI** and **ABRicate** against multiple databases
- Distinguish **acquired resistance genes** from **intrinsic efflux pumps** and **point-mutation targets**
- Score genotype-based predictions against measured MICs (sensitivity, specificity, major/very major errors)
- Explain why the same locus receives different allele names in different databases
- Recognise how **database release date** changes a result
- Interpret duplicate hits arising from draft-assembly redundancy

---

## 📊 The Reference Phenotype (AST data)

Save this as `ast_phenotypes.tsv` in your working directory. The comparison script reads it.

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

⚠️ **Tab-separated.** If you copy this through a text editor, confirm the separators are real tabs: `cat -A ast_phenotypes.tsv | head -2` should show `^I` between fields.

---

## 🔧 Part 1: Environment Setup

### 1.1 Why four environments and not one

The obvious move is one environment holding every tool:

```bash
# Don't do this — see note below
mamba create -y -n amr_all -c conda-forge -c bioconda \
  ncbi-amrfinderplus rgi abricate pandas matplotlib seaborn
```

When this tutorial was built, that solve ran for **18 minutes without completing** and pushed a 4 GB WSL2 instance into swap. RGI alone pins a large set of Python dependencies, and asking the solver to reconcile those against everything else is expensive. Four small environments resolved in about **13 minutes total** and are far easier to rebuild when one tool is upgraded.

```bash
mamba create -y -n amrfinder -c conda-forge -c bioconda ncbi-amrfinderplus
mamba create -y -n rgi       -c conda-forge -c bioconda rgi
mamba create -y -n abricate  -c conda-forge -c bioconda abricate
mamba create -y -n amrviz    -c conda-forge -c bioconda pandas matplotlib seaborn openpyxl
```

Measured solve + install times: `amrfinder` 1 min 42 s · `rgi` 4 min 20 s · `abricate` 4 min 44 s · `amrviz` 2 min 14 s.

If you have `conda` but not `mamba`, substitute `conda create`; expect it to be slower.

Verify:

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

---

## 📥 Part 2: Download the Genomes

The NCBI **Datasets API** takes an accession directly, so you never have to construct an FTP path by hand:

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

> 💡 `unzip` is not installed on a stock Ubuntu WSL image, so the one-liner above uses Python's `zipfile` module, which always ships with Python. If you prefer `unzip`, install it first with `sudo apt install unzip`.

Give the files short, meaningful names — every downstream command and output label depends on them:

```bash
cd ~/cj_amr
cp raw_dl/GCA_005281955.1/ncbi_dataset/data/GCA_005281955.1/*.fna genomes/cj_res.fna
cp raw_dl/GCA_005282025.1/ncbi_dataset/data/GCA_005282025.1/*.fna genomes/cj_sus.fna
```

### 2.1 Inspect the assemblies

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

Both are ~1.8 Mb in 25–31 contigs, which is a normal draft *C. jejuni* assembly (the species has a compact genome, ~1.6–1.9 Mb; the NCTC 11168 reference is 1.64 Mb). Confirm the strain name in the header matches the isolate you intended — `cj_res` must be **FSIS1605594 / AACMPN**.

---

## 🧪 Exercise 1: AMRFinderPlus

AMRFinderPlus is NCBI's curated detector. Its distinguishing feature for this session is the `--organism` flag: with a recognised organism it additionally screens **point mutations** in chromosomal targets, which matters enormously for *Campylobacter*, where fluoroquinolone and macrolide resistance are usually mutational rather than acquired.

### 1.1 Update the database first

```bash
conda activate amrfinder
amrfinder --update
```

This is not optional ceremony — Section "What the results mean" below shows a concrete result that changes depending on database age.

### 1.2 Run both isolates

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

Runtime is about **7 seconds per genome**. `--plus` adds stress-response and virulence elements; `--name` stamps each row with the isolate so the files can be concatenated safely.

### 1.3 Inspect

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

**Read these two tables against the AST table before going further.** Three things should stand out:

1. **`tet(O)` is present in `cj_res` and absent in `cj_sus`.** That is the entire phenotypic difference between the two isolates, visible as a single gene.
2. **No `POINT` rows appear in either isolate.** With `--organism Campylobacter`, AMRFinderPlus screened `gyrA` (the T86I substitution that drives ciprofloxacin/nalidixic acid resistance) and 23S rRNA (A2075G, macrolide resistance) and found neither. Both isolates are ciprofloxacin- and erythromycin-susceptible, so the absence is as informative as a presence would have been.
3. **`blaOXA` is in both isolates**, yet neither is reported β-lactam resistant. The OXA-61 family is near-universal in *C. jejuni*; no β-lactam was tested in this panel, so this gene is unscored. Carrying a β-lactamase gene is not the same as being resistant to the β-lactam you care about.

Count by class:

```bash
awk -F'\t' 'NR==1{for(i=1;i<=NF;i++) if($i=="Class") c=i} NR>1 && c{print $c}' \
  results/amrfinder/cj_res_amrfinder.tsv | sort | uniq -c | sort -rn
```

---

## 🧪 Exercise 2: CARD RGI

RGI predicts ORFs with Prodigal and matches them to **CARD**, reporting each hit at one of three stringencies:

| Cut_Off | Meaning |
|---|---|
| **Perfect** | exact match to a curated reference sequence |
| **Strict** | above CARD's curated per-model bitscore cutoff |
| **Loose** | below the cutoff — homologues, requires manual review |

### 2.1 Load the CARD database locally

```bash
conda activate rgi
cd ~/cj_amr

wget -q -O db/card.tar.bz2 https://card.mcmaster.ca/latest/data
tar -xjf db/card.tar.bz2 -C db ./card.json
rm db/card.tar.bz2

rgi load --card_json db/card.json --local
rgi database --version --local      # 4.0.2
```

`--local` keeps the database in the working directory instead of writing inside the conda environment — portable, and it works without write permission on the install.

### 2.2 Run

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

⚠️ **Flag gotcha:** in RGI 6.0.8 the thread flag is **`-n`** or **`--threads`**. The BLAST-style `--num_threads` that many people reach for first is rejected with `rgi main: error: unrecognized arguments: --num_threads 4`. Run `rgi main -h` if your version differs.

### 2.3 Inspect the stringency breakdown

```bash
cut -f6 results/rgi/cj_res_rgi.txt | tail -n +2 | sort | uniq -c | sort -rn
```

**Expected:**

```
   1438 Loose
      5 Strict
      2 Perfect
```

**99.5% of RGI's output is Loose.** This is the single most important thing to understand about RGI: with `--include_loose` it reports ~1,445 rows for a 1.8 Mb genome, and essentially all of it is background homology, not resistance. Omit `--include_loose` for routine work; we include it here so you can see the ratio for yourself.

The signal:

```bash
awk -F'\t' 'NR>1 && $6!="Loose" {print $6"\t"$9"\t"$10"\t"$15}' \
  results/rgi/cj_res_rgi.txt | column -t -s$'\t'
```

**Expected — `cj_res` Perfect + Strict:**

| Cut_Off | Best_Hit_ARO | %Identity | Drug Class |
|---|---|---|---|
| Strict | cmeR | 99.52 | macrolide; fluoroquinolone; cephalosporin; fusidane |
| Strict | cmeA | 96.19 | macrolide; fluoroquinolone; cephalosporin; fusidane |
| Strict | cmeC | 98.78 | macrolide; fluoroquinolone; cephalosporin; fusidane |
| Perfect | OXA-461 | 100.00 | penicillin beta-lactam |
| Strict | tet(O) | 99.84 | tetracycline |
| Strict | tet(O) | 99.84 | tetracycline |
| Perfect | OXA-461 | 100.00 | penicillin beta-lactam |

`cj_sus` returns the same list **minus both `tet(O)` rows**, with OXA-193 in place of OXA-461.

Note what has appeared that AMRFinderPlus did not report: **`cmeA`, `cmeC`, `cmeR`** — components of the CmeABC multidrug efflux pump. They are in *both* isolates. Hold that thought for Exercise 4.

---

## 🧪 Exercise 3: ABRicate — Multi-Database Screening

ABRicate does one job: BLAST the contigs against a bundled database and report hits above coverage/identity thresholds. It does no ORF calling and no point-mutation detection, but it makes database comparison trivial.

```bash
conda activate abricate
abricate --list
```

**Expected (ABRicate 1.4.0):**

| DATABASE | SEQUENCES | TYPE | DATE |
|---|---|---|---|
| ncbi | 8232 | nucl | 2026-Apr-03 |
| card | 6052 | nucl | 2026-Apr-03 |
| resfinder | 3206 | nucl | 2026-Apr-03 |
| argannot | 2224 | nucl | 2026-Apr-03 |
| megares | 6635 | nucl | 2026-Apr-03 |
| vfdb | 4592 | nucl | 2026-Apr-03 |

**Record that date.** Those databases were frozen when ABRicate was packaged. The AMRFinderPlus database you updated in Exercise 1 is dated `2026-10-29.1`. You are about to see what seven months of drift does to a result.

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

Every AMR database returns **exactly two more hits for `cj_res`** — the two `tet(O)` copies. The databases differ by a factor of nearly three in total hit count, yet agree perfectly on the difference that matters.

A cross-isolate summary in one command:

```bash
abricate --summary results/abricate/*_resfinder.tab
```

```
#FILE                                   NUM_FOUND  blaOXA-193_1    tet(O)_1
results/abricate/cj_res_resfinder.tab   2          100.00;100.00   100.00;100.00
results/abricate/cj_sus_resfinder.tab   1          100.00;100.00   .
```

The `100.00;100.00` notation means **two copies** of that gene were found, each at 100% coverage.

### 3.1 The same gene, five different names

Pull the β-lactamase call out of each database:

```bash
cd ~/cj_amr/results/abricate
for i in cj_res cj_sus; do
  for d in resfinder argannot card ncbi; do
    awk -F'\t' -v D="$d" -v I="$i" \
      'NR>1 && tolower($6) ~ /oxa/ {print I"\t"D"\t"$6"\t"$11"% id"}' ${i}_${d}.tab | head -1
  done
done
```

**Expected:**

| Isolate | Database | Gene called | % identity |
|---|---|---|---|
| cj_res | ABRicate–resfinder | `blaOXA-193_1` | 99.61 |
| cj_res | ABRicate–argannot | `(Bla)blaOXA-61` | 99.61 |
| cj_res | ABRicate–card | `OXA-605` | 99.63 |
| cj_res | ABRicate–ncbi | `blaOXA-605` | 99.63 |
| cj_res | **AMRFinderPlus** | **`blaOXA-461`** | **100.00** |

**One locus. Five names. Four of them are not exact matches.**

This is not a bug in any tool. The OXA-61 family is large and highly similar; each database contains a different subset of named alleles and reports the closest one it holds. The decisive detail is the last row: **AMRFinderPlus reports 100.00% identity because its database was updated today and contains the exact allele.** ABRicate's NCBI database — nominally the *same source* — is seven months old, lacks `blaOXA-461`, and settles for `blaOXA-605` at 99.63%.

Two tools, one database provider, different answers, entirely because of release date. This is the most practical argument for `amrfinder --update` that this dataset can offer.

---

## 📊 Exercise 4: Genotype vs. Phenotype

Now score the predictions against the MICs. Copy [`compare_results.py`](compare_results.py) and [`ast_phenotypes.tsv`](ast_phenotypes.tsv) from this repository into `~/cj_amr`, then run:

```bash
cd ~/cj_amr
conda activate amrviz
python compare_results.py
```

The script harmonises gene names across tools, applies QC thresholds (≥90% identity, ≥80% coverage; for RGI, Perfect/Strict only), converts each tool's drug-class labels into an R/S call per antibiotic, and compares with the AST table.

### 4.1 Determinants surviving QC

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
  (identical, minus every tet(O)/TETO/tetO entry)
```

### 4.2 Collapsed to gene families

Harmonising allele names onto loci gives a database-independent view:

| Gene family | cj_res (all 7 tools) | cj_sus (all 7 tools) |
|---|---|---|
| **tet(O) ribosomal protection** | **7 / 7 detected** | **0 / 7 detected** |
| blaOXA (class D β-lactamase) | 7 / 7 | 7 / 7 |
| CmeABC–CmeR efflux (intrinsic) | 3 / 7 | 3 / 7 |
| CmeDEF efflux (intrinsic) | 1 / 7 | 1 / 7 |

Unanimous agreement on the one gene that explains the phenotype — and the apparent "disagreement" between tools is entirely about **intrinsic** genes, not acquired ones.

![Resistance determinants detected by each tool](figures/gene_presence_heatmap.png)

*Top row: `tet(O)` is detected by all seven tool/database combinations in `cj_res` and by none in `cj_sus`. The `oxa-*` rows below it are the same locus under five different names. The `cme*` rows are intrinsic efflux components, present in both isolates.*

### 4.3 Scored against the MICs

| Tool | TP | TN | Major errors (FP) | Very major errors (FN) | Sensitivity | Specificity | Agreement |
|---|---|---|---|---|---|---|---|
| **AMRFinderPlus** | 1 | 17 | 0 | 0 | 1.00 | 1.00 | **100.0%** |
| **ABRicate–resfinder** | 1 | 17 | 0 | 0 | 1.00 | 1.00 | **100.0%** |
| **RGI (naive class rule)** | 1 | 7 | **10** | 0 | 1.00 | 0.41 | **44.4%** |

All three tools correctly call tetracycline resistance in `cj_res` and correctly call `cj_sus` susceptible to everything. But a naive rule applied to RGI output produces **ten major errors**, predicting macrolide and fluoroquinolone resistance in *both* isolates — including the pan-susceptible control.

![Observed AST versus genotype-predicted phenotype](figures/concordance_heatmap.png)

*Each row is one isolate–antibiotic pair. The `observed` column is the measured AST result; the rest are predictions. Red cells in the RGI column that are green in `observed` are major errors.*

### 4.4 Why RGI "fails", and why that is the wrong conclusion

The ten false positives all trace to three genes: `cmeA`, `cmeC`, `cmeR`. CARD annotates the CmeABC efflux pump with the drug classes it can export — macrolide, fluoroquinolone, cephalosporin, fusidane. The rule "a gene labelled *macrolide* implies macrolide resistance" therefore fires on every *C. jejuni* genome ever sequenced, because **CmeABC is intrinsic to the species**.

The defect is in the interpretation rule, not in RGI or CARD. CARD is *correct* that CmeABC effluxes macrolides; wild-type expression simply does not raise the MIC above the breakpoint. Over-expression — usually via a `cmeR` repressor mutation — does, which is exactly why CARD tracks the regulator.

**This is the clinically important lesson of the session.** AMRFinderPlus and ResFinder scored 100% here largely because they report *acquired* determinants and exclude intrinsic efflux by design. That makes them safer defaults for surveillance reporting. It also means they would be *blind* to a resistance mechanism driven by efflux over-expression, which RGI at least flags for review. Neither behaviour is universally right.

The matched susceptible control is what makes this diagnosable. With only `cj_res` in hand you would have had no way to know that the `cmeABC` hits were uninformative — they would have looked like corroborating evidence.

### 4.5 Output files

```
comparison/
├── all_hits_long.tsv            every hit from every tool, harmonised
├── gene_presence_matrix.tsv     determinant × (isolate | tool)
├── family_presence_matrix.tsv   collapsed to gene families
├── genotype_vs_phenotype.tsv    predicted vs observed, per isolate × drug
├── concordance_by_tool.tsv      TP/TN/FP/FN, sensitivity, specificity
├── gene_presence_heatmap.png
├── concordance_heatmap.png
├── AMR_comparison.xlsx
└── SUMMARY_REPORT.txt
```

---

## 🔍 Two Details Worth Chasing

### Why does every gene appear twice in `cj_res`?

Both `tet(O)` and `blaOXA` are reported twice by every tool. Before concluding "two copies", check the assembly:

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

**Expected:**

```
contig lengths: 95312 25784 20306
contig 25 contained in contig 8 (revcomp): True
tet(O) sequences identical: True
flanking 4 kb identical: False
```

Two different explanations for two apparently identical situations:

- **`blaOXA` ×2 is an artefact.** Contig 25 (20,306 bp) is contained *in its entirety* within contig 8 (95,312 bp), in reverse-complement orientation. This is redundancy in a draft assembly, and the two `blaOXA` hits are one locus counted twice.
- **`tet(O)` ×2 is unresolved.** The two 1,920 bp gene sequences are byte-identical, but their flanking regions are not. That is the signature of either a genuine second copy in a different genomic context (a mobile element at two sites) or an assembly break around a repeat. **Short reads cannot settle this.** Resolving it needs long-read sequencing.

Copy number matters: `tet(O)` dosage correlates with tetracycline MIC, and this isolate's MIC is >64 mg/L, at the high end. So the question is biologically live, not pedantic. Report it as "`tet(O)` detected, copy number unresolved in this draft assembly" rather than asserting either number.

### What is `arsP`?

Both isolates carry `arsP`, reported by AMRFinderPlus as `STRESS / METAL / ARSENIC` only because `--plus` was supplied. It is an organoarsenic efflux permease, part of the arsenic-resistance operon common in *Campylobacter* from poultry (roxarsone was historically used as a feed additive). It is not an antibiotic resistance gene, and it would be a reporting error to include it in an AMR profile. `--plus` output must be read with its `Type` column.

---

## 💭 Discussion Questions

1. **The one-gene explanation.** `tet(O)` is the only acquired AMR difference between the two isolates and it accounts for a ≥256-fold MIC difference. How confident would you be predicting the tetracycline MIC of a third isolate from `tet(O)` presence alone? What would shake that confidence?

2. **Intrinsic vs acquired.** If you had screened only `cj_res`, how would you have decided that `cmeABC` was not contributing to its resistance profile? What control would you need?

3. **Error severity.** The table in 4.3 separates major errors (false resistant) from very major errors (false susceptible). In a clinical laboratory, which is worse, and why does genotype-based prediction tend to produce more of one than the other?

4. **Absence of evidence.** Neither isolate carries `gyrA` T86I, and both are ciprofloxacin-susceptible. How much weight would you place on a *negative* genotypic result when deciding treatment? Does your answer change if the assembly has 25 contigs versus 1 closed chromosome?

5. **Database currency.** AMRFinderPlus called `blaOXA-461` at 100%; a seven-month-old database called `blaOXA-605` at 99.63%. Construct a scenario where this difference changes a clinical or surveillance decision.

6. **Nomenclature.** The same locus is `blaOXA-461`, `blaOXA-605`, `blaOXA-193` and `blaOXA-61` depending on the database. How should a surveillance report name it so results remain comparable across laboratories and across years?

7. **Tool selection.** Given the measured concordance, defend a tool choice for (a) a national surveillance pipeline processing 10,000 genomes/year, (b) a research project characterising a novel resistance mechanism. Should they be the same tool?

---

## 🎓 Optional Challenges

**Challenge 1 — Virulence comparison.** `cj_sus` returned 109 VFDB hits and `cj_res` returned 89. Determine which factors differ and whether the difference is biological or an assembly artefact:

```bash
cd ~/cj_amr/results/abricate
cut -f6 cj_res_vfdb.tab | tail -n +2 | sort -u > /tmp/res_vf.txt
cut -f6 cj_sus_vfdb.tab | tail -n +2 | sort -u > /tmp/sus_vf.txt
comm -3 /tmp/res_vf.txt /tmp/sus_vf.txt
```
Look closely at the capsule and flagellar loci — both are hypervariable and prone to assembly fragmentation.

**Challenge 2 — Lower the threshold.** Re-run ABRicate with `--minid 60 --mincov 40`. How many hits appear? Do any of them change a resistance call? This is the ABRicate equivalent of RGI's Loose tier.

**Challenge 3 — Resolve the `tet(O)` copy number.** Design the experiment. What data would you generate, and what result would distinguish one copy from two?

**Challenge 4 — Break the prediction.** Find a published *C. jejuni* isolate that is erythromycin-resistant, run the same pipeline, and check whether the 23S rRNA A2075G mutation is detected. Does ABRicate find it? (It cannot — and understanding why is the point.)

**Challenge 5 — MLST context.** Determine the sequence type of both isolates and establish whether they are clonally related. Does that change how you interpret the shared `blaOXA` and `cmeABC` content?

---

## ✅ Best Practice Summary

**Do**

- Run a **matched susceptible control** whenever you are interpreting a resistance genotype
- Update databases before analysis, and **record the database version in your results** — not just the tool version
- Separate **acquired genes** from **intrinsic efflux** and **point mutations** before predicting phenotype
- Report gene **families** alongside allele calls so results survive database nomenclature changes
- Check contig containment before reporting gene copy number from a draft assembly
- Treat `--plus` / stress / virulence output as a separate category from AMR

**Don't**

- Equate "gene labelled with drug class X" with "resistant to X"
- Report copy number from short-read assemblies without checking for redundancy
- Rely on a single database for allele-level naming
- Assume two tools citing the same source database will agree — check the dates
- Include intrinsic efflux components in a clinical resistance report
- Treat a negative genotypic result as proof of susceptibility

**Reproducibility checklist for any AMR report**

| Record | This session's values |
|---|---|
| Tool versions | AMRFinderPlus 4.2.22 · RGI 6.0.8 · ABRicate 1.4.0 |
| Database versions | AMRFinderPlus 2026-10-29.1 · CARD 4.0.2 · ABRicate DBs 2026-Apr-03 |
| QC thresholds | ≥90% identity, ≥80% coverage; RGI Perfect/Strict only |
| Assembly stats | cj_res 25 contigs / 1.76 Mb · cj_sus 31 contigs / 1.83 Mb |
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

| What you did | What it showed |
|---|---|
| Built four tool environments | One environment per tool resolves; a combined solve does not |
| Retrieved two matched genomes | Datasets API by accession, no FTP path construction |
| Ran AMRFinderPlus with `--organism` | `tet(O)` in `cj_res` only; no `gyrA`/23S point mutations in either |
| Ran RGI at three stringencies | 99.5% of output is Loose; intrinsic `cmeABC` in both isolates |
| Screened six ABRicate databases | Same locus, five different allele names |
| Scored genotype against MICs | 100% agreement for AMRFinderPlus and ResFinder; 44% for a naive CARD rule |

**The four takeaways**

1. One acquired gene, `tet(O)`, explains the entire phenotypic difference between these isolates — genotype-based prediction genuinely works for this mechanism.
2. Intrinsic genes are the main source of false resistance calls. A susceptible control is the cheapest way to find them.
3. Database **date** is as important as database **choice**; two tools using "NCBI" disagreed because one was seven months behind.
4. Draft assemblies hide duplication. Check contig containment before you report copy number.
