# Metagenomic Classification with Kraken 2

This tutorial describes the taxonomic classification of sequencing reads with Kraken 2, abundance estimation with Bracken, and visualisation with Krona.

> Demonstrated on published Illumina reads: one bacterial isolate (`SRR9067271`) and one ancient human gut sample from the Hallstatt salt mines in Austria (`ERR5766176`).

---

## Table of Contents

- [Overview](#overview)
- [Installation](#installation)
- [Input Data](#input-data)
- [Tutorial Steps](#tutorial-steps)
- [Output Files](#output-files)
- [Using Your Own Data](#using-your-own-data)
- [Common Problems](#common-problems)
- [Exercises](#exercises)
- [References](#references)

---

## Overview

Kraken 2 divides each read into **k-mers** of 35 bases, compares them with a database of reference genomes, and assigns the read to the taxon best supported by its k-mers.

```
Sequencing reads               Genomes + Taxonomy
        │                              │
        ▼                              ▼
  [1] Check and trim            [2] Make a taxonomy
      fastqc, fastp             [3] Build the database
        │                              │
        └──────────────┬───────────────┘
                       ▼
  [4] Classify the isolate        kraken2
  [5] Read the report
  [6] Classify the gut sample     kraken2
  [7] Test the confidence         kraken2
                       │
        ┌──────────────┼──────────────────┐
        ▼              ▼                  ▼
  [8] Abundance   [9] Plot         [10] Extract reads
      bracken         krona             krakentools
```

**Requirements:** a Linux or macOS terminal, approximately 1 GB of free disk space and an internet connection.

---

## Installation

If conda is not available, install [Miniforge](https://github.com/conda-forge/miniforge) first. Create an environment containing all required tools:

```bash
conda create -n kraken -c conda-forge -c bioconda \
    kraken2 bracken krakentools krona fastqc fastp wget

conda activate kraken
```

| Tool | Purpose |
|------|---------|
| `fastqc` | Check read quality |
| `fastp` | Remove adapters and poor-quality reads |
| `kraken2` | Give each read a species name |
| `bracken` | Estimate the abundance of each species |
| `krakentools` | Helper scripts for Kraken output |
| `krona` | Interactive pie chart |

### Verify your installation

```bash
kraken2 --version | head -1
```

**Expected output** (the version may be newer):

```text
Kraken version 2.17.2
```

> The outputs in this tutorial were made with Kraken 2.17.2, Bracken 3.1, KrakenTools 1.2.1, Krona 2.8.1, fastp 1.4.0 and FastQC 0.13.0 on Linux.

---

## Input Data

### The two samples

| Sample | Run | Description | Objective |
|---|---|---|---|
| `isolate` | `SRR9067271` | Single bacterial isolate, *Bacteroides fragilis* | Confirm the species and check for contamination |
| `gut` | `ERR5766176` | Ancient human faeces from the Hallstatt salt mines, Austria | Identify the organisms present |

The gut sample is from [Maixner *et al.* (2021)](https://doi.org/10.1016/j.cub.2021.09.031). The study reported abundant DNA of *Penicillium roqueforti* (blue cheese) and *Saccharomyces cerevisiae* (beer) in one Iron Age sample. Both fungi are included in the database used here.

### Download the reads

The four files total approximately 260 MB.

```bash
mkdir -p kraken_tutorial/genomes && cd kraken_tutorial

URL=https://raw.githubusercontent.com/nf-core/test-datasets
A=ad90eb2b6185ac34ecd214051e88cab18a91cb94
B=66db51c343d1d93c2d2aeb5f500f9b615c2bfa7d

wget -O isolate_raw_1.fastq.gz $URL/$A/data/delete_me/srst2/SRR9067271_1.fastq.gz
wget -O isolate_raw_2.fastq.gz $URL/$A/data/delete_me/srst2/SRR9067271_2.fastq.gz
wget -O gut_raw_1.fastq.gz     $URL/$B/data/fastq/ERX5474932_ERR5766176_1.fastq.gz
wget -O gut_raw_2.fastq.gz     $URL/$B/data/fastq/ERX5474932_ERR5766176_2.fastq.gz
```

```bash
for f in *_raw_*.fastq.gz; do
  echo "$f: $(( $(gzip -dc $f | wc -l) / 4 )) reads"
done
```

**Expected output:**

```text
gut_raw_1.fastq.gz: 632060 reads
gut_raw_2.fastq.gz: 632060 reads
isolate_raw_1.fastq.gz: 943847 reads
isolate_raw_2.fastq.gz: 943847 reads
```

### Download the genomes

The following six genomes form the database.

```bash
C=9248a89ada220333b7bc3c7c07af5eb229c16d5b

wget -O genomes/bacteroides.fna.gz   $URL/$C/data/fasta/GCF_016889925.1_ASM1688992v1_genomic.fna.gz
wget -O genomes/haemophilus.fna.gz   $URL/$C/data/fasta/GCF_900478275.1_34211_D02_genomic.fna.gz
wget -O genomes/streptococcus.fna.gz $URL/$C/data/fasta/GCF_002881355.1_ASM288135v1_genomic.fna.gz
wget -O genomes/penicillium.fna.gz   $URL/$C/data/tutorials/GCF_015533775.1_ASM1553377v1_genomic.fna.gz
wget -O genomes/yeast.fna            $URL/$B/data/database/raw/GCF_000146045.2_R64_genomic.fna
wget -O genomes/human_mito.fna       $URL/$B/data/database/raw/NC_012920.1.fa

gunzip genomes/*.gz
```

```bash
for f in genomes/*.fna; do
  echo "$f: $(grep -v '>' $f | tr -d '\n\r' | wc -c | tr -d ' ') bases"
done
```

**Expected output:**

```text
genomes/bacteroides.fna: 5248938 bases
genomes/haemophilus.fna: 1890469 bases
genomes/human_mito.fna: 16569 bases
genomes/penicillium.fna: 26971138 bases
genomes/streptococcus.fna: 1849989 bases
genomes/yeast.fna: 12157105 bases
```

| Genome | Reason for inclusion |
|---|---|
| *Bacteroides fragilis* | The expected species of the isolate, and a gut bacterium |
| *Penicillium roqueforti*, *Saccharomyces cerevisiae* | Food-related fungi reported in the study |
| Human mitochondrion | Detection of human DNA with a small file |
| *Haemophilus influenzae*, *Streptococcus agalactiae* | Comparison species, not expected in large amounts |

---

## Tutorial Steps

### Step 1: Check and Trim the Reads

Sequencing reads contain adapters and low-quality bases, which are removed before classification.

```bash
fastqc -t 2 gut_raw_1.fastq.gz gut_raw_2.fastq.gz
```

Open `gut_raw_1_fastqc.html` in a web browser and inspect **Adapter Content**. Ancient DNA is highly fragmented, so many reads extend into the adapter.

```bash
for s in isolate gut; do
  fastp --thread 2 \
    -i ${s}_raw_1.fastq.gz -I ${s}_raw_2.fastq.gz \
    -o ${s}_1.fastq.gz -O ${s}_2.fastq.gz \
    -h $s.fastp.html -j $s.fastp.json 2> $s.fastp.log
  echo "== $s"
  grep -A 7 "Filtering result" $s.fastp.log
done
```

| Flag | Meaning |
|------|---------|
| `-i`, `-I` | Input read 1 and read 2 |
| `-o`, `-O` | Cleaned read 1 and read 2 |
| `-h`, `-j` | Report as a web page and as a data file |

**Expected output:**

```text
== isolate
Filtering result:
reads passed filter: 1879534
reads failed due to low quality: 8142
reads failed due to too many N: 18
reads failed due to too short: 0
reads failed due to adapter dimer: 0
reads with adapter trimmed: 71506
bases trimmed due to adapters: 2473620
== gut
Filtering result:
reads passed filter: 1256294
reads failed due to low quality: 6608
reads failed due to too many N: 1218
reads failed due to too short: 0
reads failed due to adapter dimer: 0
reads with adapter trimmed: 765158
bases trimmed due to adapters: 53355216
```

**Interpretation:** Adapters were trimmed from 61% of the gut reads and 4% of the isolate reads. The mean gut read length after trimming is 108 bases; this value is used in Step 8.

---

### Step 2: Make a Small Taxonomy

Kraken 2 requires a taxonomy that defines the relationships between species. The full NCBI taxonomy is very large, so a reduced version covering the six species is used here.

Each line has four parts: **ID, parent ID, rank, name**. The IDs are real NCBI taxonomy IDs.

```bash
mkdir -p minidb/taxonomy

cat > taxa.txt <<'EOF'
1,1,no rank,root
2,1,superkingdom,Bacteria
976,2,phylum,Bacteroidota
200643,976,class,Bacteroidia
171549,200643,order,Bacteroidales
815,171549,family,Bacteroidaceae
816,815,genus,Bacteroides
817,816,species,Bacteroides fragilis
1224,2,phylum,Pseudomonadota
1236,1224,class,Gammaproteobacteria
135625,1236,order,Pasteurellales
712,135625,family,Pasteurellaceae
724,712,genus,Haemophilus
727,724,species,Haemophilus influenzae
1239,2,phylum,Bacillota
91061,1239,class,Bacilli
186826,91061,order,Lactobacillales
1300,186826,family,Streptococcaceae
1301,1300,genus,Streptococcus
1311,1301,species,Streptococcus agalactiae
2759,1,superkingdom,Eukaryota
4751,2759,kingdom,Fungi
4890,4751,phylum,Ascomycota
4891,4890,class,Saccharomycetes
4892,4891,order,Saccharomycetales
4893,4892,family,Saccharomycetaceae
4930,4893,genus,Saccharomyces
4932,4930,species,Saccharomyces cerevisiae
147545,4890,class,Eurotiomycetes
5042,147545,order,Eurotiales
1131492,5042,family,Aspergillaceae
5073,1131492,genus,Penicillium
5082,5073,species,Penicillium roqueforti
33208,2759,kingdom,Metazoa
7711,33208,phylum,Chordata
40674,7711,class,Mammalia
9443,40674,order,Primates
9604,9443,family,Hominidae
9605,9604,genus,Homo
9606,9605,species,Homo sapiens
EOF

# Convert to the two files required by Kraken 2
awk -F, '{print $1"\t|\t"$2"\t|\t"$3"\t|\t-\t|"}' taxa.txt > minidb/taxonomy/nodes.dmp
awk -F, '{print $1"\t|\t"$4"\t|\t\t|\tscientific name\t|"}' taxa.txt > minidb/taxonomy/names.dmp
```

> The tree is simplified: some NCBI ranks between these levels are left out.

---

### Step 3: Build the Database

Each genome is labelled with its taxonomy ID and added to the library. Kraken 2 then records which k-mers belong to which taxon.

```bash
add_genome () {
  # Add "|kraken:taxid|ID" to each sequence name
  sed "s/^>\([^ ]*\)/>\1|kraken:taxid|$2/" genomes/$1.fna > genomes/$1.tagged.fna
  kraken2-build --add-to-library genomes/$1.tagged.fna --db minidb
}

add_genome bacteroides   817
add_genome haemophilus   727
add_genome streptococcus 1311
add_genome penicillium   5082
add_genome yeast         4932
add_genome human_mito    9606
```

Check the first label in each file:

```bash
for f in genomes/*.tagged.fna; do head -1 $f | cut -d' ' -f1; done
```

**Expected output:**

```text
>NZ_CP069563.1|kraken:taxid|817
>NZ_LS483480.1|kraken:taxid|727
>NC_012920.1|kraken:taxid|9606
>NW_024067565.1|kraken:taxid|5082
>NZ_CP019811.1|kraken:taxid|1311
>NC_001133.9|kraken:taxid|4932
```

Build the database:

```bash
kraken2-build --build --db minidb --threads 2
```

> **Note:** Do not request more threads than are available, or the build stops with the message `OMP only wants you to use ... threads`. Check with `nproc` (Linux) or `sysctl -n hw.ncpu` (macOS).

```bash
ls -lh minidb/*.k2d | awk '{print $5, $NF}'
```

**Expected output:**

```text
81M minidb/hash.k2d
64 minidb/opts.k2d
2.9K minidb/taxo.k2d
```

These three `.k2d` files form the database. `hash.k2d` contains the k-mer information and is loaded into memory.

---

### Step 4: Classify the Isolate

Each read pair is compared with the database and assigned to a taxon where possible.

```bash
kraken2 \
  --db minidb \
  --threads 2 \
  --paired \
  --gzip-compressed \
  --report isolate.report \
  --output isolate.kraken \
  isolate_1.fastq.gz isolate_2.fastq.gz
```

| Flag | Meaning |
|------|---------|
| `--db` | The database folder |
| `--paired` | The two files are read 1 and read 2 of the same fragments |
| `--gzip-compressed` | The input files are `.gz` |
| `--report` | Summary for each taxon. This is the main result file |
| `--output` | One line for each read pair |

**Expected output** (processing speed will differ):

```text
939767 sequences (275.81 Mbp) processed in 11.290s (4994.4 Kseq/m, 1465.77 Mbp/m).
  378345 sequences classified (40.26%)
  561422 sequences unclassified (59.74%)
```

---

### Step 5: Read the Report

```bash
cat isolate.report
```

**Expected output** (shortened: some lines between domain and species are left out):

```text
 59.74	561422	561422	U	0	unclassified
 40.26	378345	0	R	1	root
 40.26	378343	1	D	2	  Bacteria
 40.26	378334	378334	S	817	              Bacteroides fragilis
  0.00	7	7	S	1311	              Streptococcus agalactiae
  0.00	1	1	S	727	              Haemophilus influenzae
  0.00	2	0	D	2759	  Eukaryota
  0.00	1	1	S	4932	                Saccharomyces cerevisiae
  0.00	1	1	S	5082	                Penicillium roqueforti
```

| Column | Meaning |
|-------:|---------|
| 1 | Percent of read pairs in this taxon **and everything below it** |
| 2 | Number of read pairs in this taxon and everything below it |
| 3 | Number of read pairs given to **exactly** this taxon |
| 4 | Rank: U unclassified, R root, D domain, K kingdom, P phylum, C class, O order, F family, G genus, S species |
| 5 | NCBI taxonomy ID |
| 6 | Name, indented to show the tree |

To display only the unclassified and species lines:

```bash
awk -F'\t' '$4=="U" || $4=="S"' isolate.report
```

**Interpretation**

- **Species:** 378,334 of the 378,345 classified read pairs are *Bacteroides fragilis*, as expected.
- **Contamination:** Only 10 read pairs were assigned to other species, which is negligible. Species absent from the database cannot be excluded.
- **Unclassified reads (60%):** The database contains one strain of *B. fragilis*, and the isolate is a divergent strain (about 6% difference in the reads that align).

#### The per-read file

```bash
grep -m 1 '^C' isolate.kraken
```

**Expected output:**

```text
C	SRR9067271.2	817	150|147	817:9 0:5 817:4 0:16 817:21 0:55 817:5 0:1 |:| 0:8 817:84 0:5 817:2 0:14
```

| Part | Meaning |
|------|---------|
| `C` | Classified (`U` means unclassified) |
| `SRR9067271.2` | Read name |
| `817` | Taxonomy ID given to the read: *Bacteroides fragilis* |
| `150\|147` | Length of read 1 and read 2 |
| `817:9 0:5 ...` | 9 k-mers matched taxon 817, then 5 k-mers matched nothing, and so on |
| `\|:\|` | Separates read 1 from read 2 |

---

### Step 6: Classify the Gut Sample

```bash
kraken2 --db minidb --threads 2 --paired --gzip-compressed \
  --report gut.report --output gut.kraken \
  gut_1.fastq.gz gut_2.fastq.gz

awk -F'\t' '$4=="U" || $4=="S"' gut.report
```

**Expected output** (after the summary lines):

```text
 99.56	625386	625386	U	0	unclassified
  0.21	1316	1316	S	817	              Bacteroides fragilis
  0.14	863	863	S	1311	              Streptococcus agalactiae
  0.04	255	255	S	727	              Haemophilus influenzae
  0.02	151	151	S	9606	                Homo sapiens
  0.00	20	20	S	5082	                Penicillium roqueforti
  0.00	10	10	S	4932	                Saccharomyces cerevisiae
```

**Interpretation**

- More than 99% of read pairs are unclassified because most gut bacteria are absent from the database. **The database determines what can be detected.**
- *Streptococcus agalactiae* and *Haemophilus influenzae* are unexpected and are tested in Step 7.

---

### Step 7: Test the Results with a Confidence Threshold

By default, a few matching k-mers can be sufficient to classify a read. The `--confidence` option sets the minimum fraction of k-mers that must support the assignment, from 0 (default) to 1 (strictest).

```bash
for c in 0 0.1 0.3 0.5; do
  kraken2 --db minidb --threads 2 --paired --gzip-compressed \
    --confidence $c --report gut_conf_$c.report --output - \
    gut_1.fastq.gz gut_2.fastq.gz 2> /dev/null
  echo "== confidence $c"
  awk -F'\t' '$4=="S" {print $2, $6}' gut_conf_$c.report | tr -s ' '
done
```

**Expected output:**

```text
== confidence 0
1316 Bacteroides fragilis
863 Streptococcus agalactiae
255 Haemophilus influenzae
151 Homo sapiens
20 Penicillium roqueforti
10 Saccharomyces cerevisiae
== confidence 0.1
673 Bacteroides fragilis
314 Streptococcus agalactiae
51 Haemophilus influenzae
150 Homo sapiens
6 Penicillium roqueforti
1 Saccharomyces cerevisiae
== confidence 0.3
266 Bacteroides fragilis
73 Streptococcus agalactiae
12 Haemophilus influenzae
150 Homo sapiens
1 Penicillium roqueforti
== confidence 0.5
124 Bacteroides fragilis
28 Streptococcus agalactiae
5 Haemophilus influenzae
144 Homo sapiens
```

Summary:

| Species | 0 | 0.1 | 0.3 | 0.5 | Retained at 0.5 |
|---|---:|---:|---:|---:|---:|
| *Homo sapiens* (mitochondrion) | 151 | 150 | 150 | 144 | **95%** |
| *Bacteroides fragilis* | 1,316 | 673 | 266 | 124 | 9% |
| *Streptococcus agalactiae* | 863 | 314 | 73 | 28 | 3% |
| *Haemophilus influenzae* | 255 | 51 | 12 | 5 | 2% |
| *Penicillium roqueforti* | 20 | 6 | 1 | 0 | 0% |
| *Saccharomyces cerevisiae* | 10 | 1 | 0 | 0 | 0% |

**Interpretation**

- ***Homo sapiens*:** Well supported, as the count is stable. Kraken 2 cannot distinguish ancient DNA from modern contamination.
- ***Streptococcus* and *Haemophilus*:** Probably false. About 90% of the *Streptococcus* reads that aligned fall in ribosomal RNA genes, which are similar across bacteria.
- ***Bacteroides fragilis*:** Uncertain; some reads may come from related species.
- **Fungi:** Not supported in this run.

**Species with low counts, or counts that fall sharply at higher confidence, should not be reported as findings.** Strict values also remove correct reads: at 0.5, only 6.62% of the isolate read pairs remain classified. A value of 0.1 is a reasonable starting point.

---

### Step 8: Estimate Abundance with Bracken

Some reads can only be assigned to a higher rank, such as genus. Bracken redistributes these reads among species to estimate abundance.

Prepare the database for the read length. The mean gut read length is 108 bases, so 100 is used:

```bash
bracken-build -d minidb -t 2 -k 35 -l 100
```

Run Bracken on the report generated with confidence 0.1:

```bash
bracken -d minidb -i gut_conf_0.1.report -o gut.bracken -w gut.bracken.report -r 100 -l S -t 10
```

| Flag | Meaning |
|------|---------|
| `-r 100` | Read length. It must match `-l` in `bracken-build` |
| `-l S` | Estimate at species level (`G` for genus) |
| `-t 10` | Ignore species with fewer than 10 reads |

> **Note:** `-t` means **threads** in `bracken-build`, but **minimum reads** in `bracken`.

```bash
cut -f1,4-7 gut.bracken
```

**Expected output:**

```text
name	kraken_assigned_reads	added_reads	new_est_reads	fraction_total_reads
Bacteroides fragilis	673	0	673	0.56650
Streptococcus agalactiae	314	0	314	0.26431
Haemophilus influenzae	51	0	51	0.04293
Homo sapiens	150	0	150	0.12626
```

**Interpretation**

- The fractions refer only to the 1,188 read pairs used by Bracken. *B. fragilis* is 57% of these, but 0.11% of the whole sample. The unclassified share must always be reported.
- Bracken does not remove false assignments, such as *Streptococcus* here.
- Values represent the proportion of **reads**, not of cells.

---

### Step 9: Make an Interactive Plot with Krona

```bash
for s in isolate gut; do
  kreport2krona.py -r $s.report -o $s.krona.txt
done

ktImportText isolate.krona.txt gut.krona.txt -o samples.krona.html
```

Open `samples.krona.html` in a web browser. Select a sample on the left, and click on a group to expand it.

**Expected output:**

*Isolate:* 60% of read pairs are unclassified and 40% are *Bacteroides fragilis*.

![Krona plot of the isolate](krona_isolate.png)

*Gut sample:* 99.56% of read pairs are unclassified, which Krona rounds to 100%.

![Krona plot of the gut sample](krona_gut.png)

> **Note:** `ktUpdateTaxonomy.sh` is not required for `ktImportText`.

---

### Step 10: Extract the Reads of One Species (optional)

Reads of a single organism can be extracted for further analysis, such as assembly. The example extracts the human reads (taxonomy ID 9606) from the gut sample.

```bash
extract_kraken_reads.py \
  -k gut.kraken \
  -r gut.report \
  -s1 gut_1.fastq.gz -s2 gut_2.fastq.gz \
  -t 9606 --include-children \
  --fastq-output \
  -o human_1.fastq -o2 human_2.fastq
```

```bash
echo "$(( $(wc -l < human_1.fastq) / 4 )) read pairs extracted"
```

**Expected output:**

```text
151 read pairs extracted
```

This equals the *Homo sapiens* count in the report. The `--exclude` option retains all reads except these. For host removal in a study, use the complete human genome.

---

## Output Files

| File | Description |
|------|-------------|
| `minidb/` | The Kraken 2 and Bracken database |
| `*.fastp.html` | Trimming report for each sample |
| `isolate.report`, `gut.report` | Kraken 2 summary for each taxon |
| `isolate.kraken`, `gut.kraken` | Classification of each read pair |
| `gut_conf_*.report` | Reports at different confidence values |
| `gut.bracken` | Estimated abundance of each species |
| `samples.krona.html` | Interactive plot of both samples |
| `human_1.fastq`, `human_2.fastq` | Reads of one species |

---

## Using Your Own Data

`minidb` contains only six species and is not suitable for research. Use a pre-built database instead. Those listed below include Bracken files for common read lengths, so `bracken-build` is not required.

| Database | Contents | Download | Size when unpacked |
|---|---|---:|---:|
| Viral | Viruses | 0.5 GB | 0.6 GB |
| **Standard-8** | Bacteria, archaea, viruses, plasmids, human; reduced to 8 GB | 5.5 GB | 7.5 GB |
| **PlusPF-8** | Standard plus protozoa and fungi; reduced to 8 GB | 5.5 GB | 7.5 GB |
| Standard | The full version | 84.6 GB | 109.4 GB |

Sizes are for the October 2026 release. See the [full list](https://benlangmead.github.io/aws-indexes/k2) for newer versions.

The database is normally loaded into memory and should be smaller than the available RAM. The reduced versions are less sensitive than the full version.

Replace `my_1.fastq.gz` and `my_2.fastq.gz` with trimmed, host-removed reads:

```bash
mkdir -p k2_standard_08 && cd k2_standard_08
wget https://genome-idx.s3.amazonaws.com/kraken/k2_standard_08_GB_20261022.tar.gz
tar -xzf k2_standard_08_GB_20261022.tar.gz
cd ..

kraken2 --db k2_standard_08 --threads 2 --paired --gzip-compressed \
  --confidence 0.1 \
  --report my.report --output my.kraken \
  my_1.fastq.gz my_2.fastq.gz

bracken -d k2_standard_08 -i my.report -o my.bracken -r 150 -l S -t 10
```

### Suggested practice samples

- **The gut sample from this tutorial**, with PlusPF-8 and `-r 100` for Bracken. Compare the unclassified share with the 99.56% in Step 6.
- **The SARS-CoV-2 reads from the variant calling tutorial** (`SRR11140744`), to identify other organisms in the sample.

### Checklist

- Trim the reads and remove host reads before classification.
- Process a blank control in the same way, and treat species found in both with caution.
- Use the same database version for all samples in a study.
- Record the Kraken 2 version, database name and date, and confidence value.
- Detection of DNA does not prove that an organism is alive or causing disease.

---

## Common Problems

| Problem | Likely cause | Solution |
|---|---|---|
| `OMP only wants you to use ... threads` | More threads requested than the computer has | Use a smaller `--threads` value |
| The run is "Killed", or memory cannot be allocated | The database is larger than your RAM | Use a smaller database, or add `--memory-mapping` (slower) |
| Most reads are unclassified | The species or strain is not in the database | Try a broader database |
| Unexpected species with few reads | Reads from absent species are assigned to the closest genome | Raise `--confidence`; use a broader database |
| Bracken cannot find the `kmer_distrib` file | No Bracken file for this read length | Run `bracken-build` with the required read length, or use the closest one available |
| `command not found` | The environment is not active | Run `conda activate kraken` |

---

## Exercises

1. **Effect of a missing genome.** Repeat Steps 2 and 3 with a new folder, `minidb2`, without adding the *Bacteroides* genome. Classify the isolate again and compare the results.

2. **Second gut sample.** Download run `ERR5766181` from the same study, trim it as in Step 1, and classify it with `--confidence 0` and `--confidence 0.5`. Which species retains most of its read pairs? Use the same terminal session, so that `$URL` and `$B` remain set.

   ```bash
   wget -O gut2_raw_1.fastq.gz $URL/$B/data/fastq/ERX5474937_ERR5766181_1.fastq.gz
   wget -O gut2_raw_2.fastq.gz $URL/$B/data/fastq/ERX5474937_ERR5766181_2.fastq.gz
   ```

3. **Interpretation.** Evaluate this statement: "The gut sample contains *Haemophilus influenzae*, because Kraken 2 found 255 read pairs."

<details>
<summary>Answers</summary>

1. Unclassified read pairs rise to 938,067 of 939,767 (99.82%). *Streptococcus agalactiae* rises from 7 to 800 read pairs and *Haemophilus influenzae* from 1 to 609. These are false assignments to the closest genomes available.
2. *Homo sapiens* (76 to 73). *Bacteroides fragilis* falls from 685 to 70, *Streptococcus agalactiae* from 415 to 27, and *Penicillium roqueforti* from 28 to 0.
3. The statement is not supported. Only 5 of the 255 read pairs remain at confidence 0.5, and the database contains few bacteria. A larger database is required.

</details>

---

## References

- Kraken 2: Wood DE, Lu J, Langmead B (2019) *Genome Biology* 20:257. [Manual](https://github.com/DerrickWood/kraken2/wiki/Manual)
- Bracken: Lu J *et al.* (2017) *PeerJ Computer Science* 3:e104
- Gut samples: Maixner F *et al.* (2021) *Current Biology* 31:5149–5162. [doi:10.1016/j.cub.2021.09.031](https://doi.org/10.1016/j.cub.2021.09.031), ENA project PRJEB44507
- Pre-built databases: [benlangmead.github.io/aws-indexes/k2](https://benlangmead.github.io/aws-indexes/k2)
- Copies of the reads and genomes: [nf-core/test-datasets](https://github.com/nf-core/test-datasets)
