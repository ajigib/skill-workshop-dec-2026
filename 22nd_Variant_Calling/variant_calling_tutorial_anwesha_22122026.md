# 🧬 SNP & Variant Calling Pipeline

A complete bioinformatics pipeline for detecting **Single Nucleotide Polymorphisms (SNPs)** from raw Illumina paired-end reads using FastQC, BWA-MEM, SAMtools, and BCFtools.

> Demonstrated on SARS-CoV-2 (reference GCF_009858895.2) with shotgun reads from run `SRR11140744`

---

## 📋 Table of Contents

- [Overview](#overview)
- [Installation](#installation)
- [Input Data](#input-data)
- [Pipeline Steps](#pipeline-steps)
- [Output Files](#output-files)
- [Quick Reference](#quick-reference)
- [Using Your Own Data](#using-your-own-data)
- [Whats Next](#whats-next)

---

## Overview

This pipeline takes raw sequencing reads (FASTQ files) and a reference genome, aligns the reads, cleans up the alignment, and then identifies positions in the genome where your sample differs from the reference. Single-letter differences are the SNPs.

```
FASTQ reads + Reference FASTA
        │
        ▼
  [1] Check read quality      fastqc
        │
        ▼
  [2] Index reference         bwa index, samtools faidx
        │
        ▼
  [3] Align reads             bwa mem
        │
        ▼
  [4] SAM → BAM + name sort   samtools view, samtools sort -n
        │
        ▼
  [5] Fix mate information    samtools fixmate -m
        │
        ▼
  [6] Sort by position        samtools sort
        │
        ▼
  [7] Mark duplicates         samtools markdup
        │
        ▼
  [8] Variant calling         bcftools mpileup | bcftools call --ploidy 1
        │
        ▼
  [9] Filter variants         bcftools filter -e 'QUAL<30 || DP<10'
        │
        ├──► [10] Extract SNPs          bcftools view -v snps
        ├──► [11] Build the consensus   bcftools consensus
        └──► [12] Find mixed positions  bcftools call (default ploidy)
```

Each step shows the **expected output**, so you can check that it worked before moving on.

---

## Installation

### Option 1: Install conda (if you don't have it yet)

Conda is a package and environment manager. Miniforge is a small installer for it that is already set up for the `conda-forge` channel. If you already have conda, skip to Option 2.

```bash
# Download the installer (Linux or macOS, including Apple Silicon)
curl -L -O "https://github.com/conda-forge/miniforge/releases/latest/download/Miniforge3-$(uname)-$(uname -m).sh"

# Run the installer
bash Miniforge3-$(uname)-$(uname -m).sh

# Follow the on-screen prompts, open a new terminal, then check that it works
conda --version
```

### Option 2: Create the environment and install all tools

The command below creates an isolated environment called `bioset1` and installs everything in one go.

```bash
conda create -n bioset1 -c conda-forge -c bioconda \
    fastqc \
    bwa \
    samtools \
    bcftools \
    htslib

# Activate the environment before running any pipeline commands
conda activate bioset1
```

> 💡 **What is a conda environment?** Think of it as a clean, isolated workspace where all your tools live together without interfering with anything else on your system. You activate it before working and deactivate it when done.

> The order of the channels matters: `conda-forge` comes first, then `bioconda`.

### Verify your installation

```bash
fastqc --version
bwa 2>&1 | grep Version
samtools --version | head -1
bcftools --version | head -1
tabix --version | head -1
```

You should see a version number for each tool. If a command fails with "command not found", install that tool again with `conda install -n bioset1 -c conda-forge -c bioconda <tool>`.

| Tool | Minimum version | Purpose |
|------|----------------|---------|
| `fastqc` | any recent version | Check read quality |
| `bwa` | ≥0.7.17 | Align reads to the reference genome |
| `samtools` | ≥1.17 | Work with alignment files (BAM/SAM) |
| `bcftools` | ≥1.17 | Call and filter variants |
| `htslib` | ≥1.17 | Provides `bgzip` and `tabix` for compressed VCF files |

---

## Input Data

### About the sample

`SRR11140744` is a **shotgun** sequencing run (random priming, Illumina MiSeq) of the SARS-CoV-2 isolate USA-WI1/2020, from Madison, Wisconsin, grown in Vero STAT-1 KO cells.

We use a small public copy of this run from the nf-core project. It holds 10,092 read pairs, so every step finishes in seconds.

> ⚠️ **Shotgun or amplicon?** In shotgun data, fragments start at random places in the genome. In amplicon data, specific primers copy fixed regions, so many different molecules start and end at exactly the same place. This pipeline is for **shotgun** data. See [Using Your Own Data](#using-your-own-data) for amplicon data.

### Download the reference genome

The reference genome is the sequence your reads are compared against. Here we use the SARS-CoV-2 reference from NCBI.

```bash
mkdir -p variant_calling && cd variant_calling

wget https://ftp.ncbi.nlm.nih.gov/genomes/all/GCF/009/858/895/GCF_009858895.2_ASM985889v3/GCF_009858895.2_ASM985889v3_genomic.fna.gz

# Decompress it and give it a simpler name
gunzip -c GCF_009858895.2_ASM985889v3_genomic.fna.gz > ref.fa
```

### Download the paired-end reads

Paired-end sequencing reads each DNA fragment from both ends, giving two files per sample (R1 and R2).

```bash
URL=https://raw.githubusercontent.com/nf-core/test-datasets/0352d53e2f93f46b4d38a057231db9700f0e9d12/illumina/sispa

wget -O covid_1.fastq.gz $URL/SRR11140744_R1.fastq.gz
wget -O covid_2.fastq.gz $URL/SRR11140744_R2.fastq.gz
```

Check that both files hold the same number of reads. Each read uses four lines:

```bash
for f in covid_1.fastq.gz covid_2.fastq.gz; do
  echo "$f: $(( $(zcat $f | wc -l) / 4 )) reads"
done
```

**Expected output:**

```text
covid_1.fastq.gz: 10092 reads
covid_2.fastq.gz: 10092 reads
```

> On macOS, use `gzcat` instead of `zcat`.

---

## Pipeline Steps

### Step 1: Check Read Quality with FastQC

**In simple terms:** Before using the reads, we check that the sequencing went well. Poor-quality bases or leftover adapter sequences can look like variants later.

```bash
mkdir -p qc
fastqc --extract --outdir qc covid_1.fastq.gz covid_2.fastq.gz
```

Open `qc/covid_1_fastqc.html` in a web browser to see the plots, or print the summary:

```bash
cut -f1,2 qc/covid_1_fastqc/summary.txt
```

**Expected output:**

```text
PASS	Basic Statistics
PASS	Per base sequence quality
PASS	Per tile sequence quality
PASS	Per sequence quality scores
FAIL	Per base sequence content
WARN	Per sequence GC content
PASS	Per base N content
WARN	Sequence Length Distribution
WARN	Sequence Duplication Levels
WARN	Overrepresented sequences
PASS	Adapter Content
```

**How to read this result:**

- **Per base sequence quality** and **Adapter Content** matter most here. Both PASS, so these reads do not need trimming.
- **Per base sequence content** fails. This is common in randomly primed libraries, because the primers leave a bias in the first few bases. It is not a reason to discard the data.
- FastQC was designed for large genomes. A WARN is a prompt to look at the plot, not proof of a problem.

---

### Step 2: Index the Reference Genome

**In simple terms:** Before we can search the reference quickly, we build an "index", similar to the index of a book. We build two: one for BWA (read alignment) and one for SAMtools (jumping to any position).

```bash
bwa index ref.fa
samtools faidx ref.fa
```

```bash
cut -f1,2 ref.fa.fai
```

**Expected output:**

```text
NC_045512.2	29903
```

The reference is one sequence, `NC_045512.2`, of 29,903 bases.

| File | Created by | Used by |
|------|-----------|---------|
| `ref.fa.amb`, `.ann`, `.bwt`, `.pac`, `.sa` | `bwa index` | `bwa mem` in Step 3 |
| `ref.fa.fai` | `samtools faidx` | `bcftools mpileup` in Step 8 |

> ⏱️ For SARS-CoV-2 this takes less than a second. For a large genome such as human, `bwa index` can take an hour or more, but you do it only once per reference.

---

### Step 3: Align Reads with BWA-MEM

**In simple terms:** BWA-MEM takes each short read and finds the best matching place for it in the reference genome, like placing puzzle pieces onto a picture. We also attach a "label" (a read group) to every read, which carries the sample name into the final VCF.

```bash
bwa mem \
  -t 4 \
  -R '@RG\tID:covid\tSM:covid\tPL:illumina' \
  ref.fa \
  covid_1.fastq.gz \
  covid_2.fastq.gz \
  > covid.sam
```

| Flag | Meaning |
|------|---------|
| `-t 4` | Use 4 CPU threads |
| `-R '@RG\t...'` | Attach a read group to every aligned read |
| `> covid.sam` | Save the output as a SAM file (a plain-text alignment format) |

> **Read group fields:** `ID` = run identifier, `SM` = sample name (the column header in your VCF), `PL` = sequencing platform.

> `bwa mem` reads `.gz` files directly, so there is no need to unzip them.

---

### Step 4: Convert SAM to BAM and Sort by Read Name

**In simple terms:** SAM is plain text and large. We compress it to BAM, then sort it so that each read sits next to its partner. The next step needs this.

```bash
# Convert SAM (plain text) to BAM (compressed binary)
samtools view -@ 4 -b covid.sam > covid.bam

# Sort by read name so that each pair is together
samtools sort -@ 4 -n -o covid.querysort.bam covid.bam
```

| Flag | Meaning |
|------|---------|
| `-@ 4` | Use 4 extra CPU threads |
| `-b` | Write BAM output |
| `-n` | Sort by read name (not genome position) |

---

### Step 5: Fix Mate Information

**In simple terms:** Each read should "know" the position and orientation of its partner (its mate). This step fills in those details, which are needed to find duplicates.

```bash
samtools fixmate -@ 4 -m covid.querysort.bam covid.fixmate.bam
```

| Flag | Meaning |
|------|---------|
| `-m` | Add a mate score tag, required by `samtools markdup` in Step 7 |

---

### Step 6: Re-sort by Genome Position

**In simple terms:** We now sort the reads by their position in the genome, like pages in a book. All later tools expect this order.

```bash
samtools sort -@ 4 -o covid.positionsort.bam covid.fixmate.bam
```

---

### Step 7: Mark PCR Duplicates

**In simple terms:** During library preparation, PCR can make several copies of the same original fragment. Counting those copies as separate evidence would make us too confident. This step flags them so that the variant caller ignores them. The reads are **flagged, not deleted**.

```bash
samtools markdup -@ 4 covid.positionsort.bam covid.markdup.bam
samtools index covid.markdup.bam
```

> ⚠️ Mark duplicates in **shotgun** data only. In amplicon data nearly all reads look like duplicates, even when they come from different molecules, so this step would remove most of your real evidence.

✅ `covid.markdup.bam` is your **final cleaned alignment**. Check it:

```bash
samtools flagstat covid.markdup.bam | grep -E 'primary$|primary duplicates|primary mapped|properly paired'
samtools coverage covid.markdup.bam
```

**Expected output:**

```text
20184 + 0 primary
358 + 0 primary duplicates
20184 + 0 primary mapped (100.00% : N/A)
19986 + 0 properly paired (99.02% : N/A)
#rname	startpos	endpos	numreads	covbases	coverage	meandepth	meanbaseq	meanmapq
NC_045512.2	1	29903	20358	29868	99.883	148.534	38.4	60
```

**How to read this result:**

- 20,184 primary reads = 2 × 10,092 read pairs, so no reads were lost.
- Only 358 reads (1.8%) are duplicates, which is a healthy value for shotgun data.
- The mean depth is about 149x and 99.9% of the genome is covered.

---

### Step 8: Variant Calling

**In simple terms:** BCFtools looks at every position, stacks up the reads that cover it, and counts how many show the reference base and how many show something else. A statistical model then decides which differences are likely to be real.

```bash
bcftools mpileup \
  --threads 4 \
  -d 10000 \
  -Ou \
  -f ref.fa \
  covid.markdup.bam \
| bcftools call \
  --threads 4 \
  --ploidy 1 \
  -mv \
  -Oz \
  -o covid.vcf.gz

bcftools index covid.vcf.gz
```

| Flag | Tool | Meaning |
|------|------|---------|
| `-d 10000` | mpileup | Use up to 10,000 reads per position. The default is only 250, which is too low for most virus data |
| `-Ou` | mpileup | Stream uncompressed output straight into `bcftools call` |
| `-f ref.fa` | mpileup | Compare the reads with this reference |
| `--ploidy 1` | call | A virus has **one** copy of its genome. The default is 2, as in humans |
| `-m` | call | Use the multiallelic caller |
| `-v` | call | Output only positions with a variant |
| `-Oz` | call | Write a compressed `.vcf.gz` file |

#### How to read a VCF line

A full VCF line is long. `bcftools query` prints only the fields you ask for:

```bash
bcftools query -H -f '%POS\t%REF\t%ALT\t%QUAL\t%INFO/DP\t%INFO/DP4\t[%GT]\n' covid.vcf.gz
```

**Expected output:**

```text
#[1]POS	[2]REF	[3]ALT	[4]QUAL	[5]DP	[6]DP4	[7]covid:GT
20	C	A	8.99921	1	0,0,0,1	1
17373	C	T	225.417	112	0,0,36,30	1
20297	AATTA	AA	228.403	29	0,2,12,13	1
```

| Field | Meaning |
|-------|---------|
| POS | Position in the genome |
| REF, ALT | The base(s) in the reference, and the base(s) in your sample |
| QUAL | Confidence that the variant is real. Higher is better |
| DP | Number of reads covering the position, whichever base they show |
| DP4 | High-quality reads, split into: reference forward, reference reverse, alternate forward, alternate reverse |
| GT | Genotype. With one genome copy, `1` means the alternate allele |

Three variants were called:

- **17373 C→T** is a SNP. All 66 high-quality reads show T, on both strands. This is very strong evidence.
- **20297 AATTA→AA** is an **indel**: three bases are deleted.
- **20 C→A** rests on a single read and has a very low QUAL. We should not trust it.

> **SNP vs indel in plain language**
> - SNP: one letter changes to another. For example, position 17373 is `C` in the reference but `T` in this sample.
> - Indel: one or more letters are inserted or deleted. For example, `AGTC` becomes `AGC` (one base removed).

---

### Step 9: Filter Variants

**In simple terms:** Not every variant in the file is reliable. We apply two cut-offs and discard anything that fails either of them.

```bash
bcftools filter \
  -e 'QUAL<30 || DP<10' \
  covid.vcf.gz \
  -Oz -o covid.filtered.vcf.gz

bcftools index covid.filtered.vcf.gz
```

| Filter | Plain-language meaning |
|--------|----------------------|
| `QUAL<30` | Less than 99.9% confident that this is a real variant, so discard it |
| `DP<10` | Fewer than 10 reads cover this position, so there is not enough evidence |

> `-e` means **exclude** variants for which the condition is true.

```bash
bcftools query -f '%POS\t%REF\t%ALT\t%QUAL\t%INFO/DP\n' covid.filtered.vcf.gz
```

**Expected output:**

```text
17373	C	T	225.417	112
20297	AATTA	AA	228.403	29
```

The weak call at position 20 is gone. The SNP and the deletion remain.

> ⚠️ A SNP can be missing from this file because the position had **too few reads**, not because the sample matches the reference. Step 11 deals with this.

---

### Step 10: Extract SNPs Only

**In simple terms:** The filtered file still holds every type of variant. Here we keep only the single-letter changes.

```bash
bcftools view -v snps covid.filtered.vcf.gz -Oz -o covid.snps.vcf.gz
bcftools index covid.snps.vcf.gz

bcftools view -H covid.snps.vcf.gz | wc -l
```

**Expected output:**

```text
1
```

✅ `covid.snps.vcf.gz` is your **final SNP list**. It holds one SNP, C17373T.

> One SNP is a sensible result here. This virus was collected in early 2020, soon after the reference genome, so it had little time to change. Later variants carry dozens of SNPs.

---

### Step 11: Build the Consensus Sequence

**In simple terms:** The consensus is the full genome sequence of **your sample**: the reference with your variants written into it. Lineage tools such as Pangolin and Nextclade need this FASTA file.

Positions with fewer than 10 reads are replaced by `N` ("unknown"), so that we do not claim they match the reference.

```bash
# List positions with depth below 10 (BED format)
samtools depth -a -J covid.markdup.bam \
  | awk '$3<10 {print $1"\t"$2-1"\t"$2}' > covid.lowdepth.bed

# Write the variants into the reference and mask the low-depth positions
bcftools consensus -f ref.fa -m covid.lowdepth.bed covid.filtered.vcf.gz > covid.consensus.fa
```

```bash
echo "Length: $(grep -v '>' covid.consensus.fa | tr -d '\n' | wc -c)"
echo "Ns:     $(grep -v '>' covid.consensus.fa | tr -cd 'N' | wc -c)"
```

**Expected output:**

```text
Length: 29900
Ns:     710
```

The consensus is 29,900 bases long, 3 shorter than the reference, because of the 3-base deletion. About 2.4% of it is unknown.

| Flag | Meaning |
|------|---------|
| `-a` | Report every position, even those with no reads |
| `-J` | Count reads that span a deletion, so that a real deletion is not mistaken for low depth |
| `-m` | Replace the listed positions with `N` |

> We use `covid.filtered.vcf.gz` (SNPs **and** indels) here. Using the SNP-only file would lose the deletion.

---

### Step 12: Look for Mixed Positions (optional)

**In simple terms:** With `--ploidy 1`, the caller picks **one** base at each position. A sample can contain a mixture of slightly different viruses, and that setting hides the less common ones. Calling again with the default ploidy brings such positions to light: they appear with genotype `0/1`.

```bash
bcftools mpileup -d 10000 -Ou -f ref.fa covid.markdup.bam \
  | bcftools call -mv \
  | bcftools view -v snps -e 'QUAL<30 || DP<10' \
  | bcftools query -f '%POS\t%REF\t%ALT\t%INFO/DP4\t[%GT]\n' \
  | awk '{split($4,d,","); print $0"\t"(d[3]+d[4])/(d[1]+d[2]+d[3]+d[4])}'
```

**Expected output:**

```text
11335	G	T	47,64,25,29	0/1	0.327273
17373	C	T	0,0,36,30	1/1	1
```

The last column is the **alternate allele fraction**: the share of reads showing the alternate base.

- **17373** has a fraction of 1, so every read carries the change.
- **11335** has a fraction of about 0.33, so about one third of the reads show T and the rest show the reference G. This suggests a mixture.

> For serious work on low-frequency variants, use a dedicated tool such as LoFreq or iVar.

---

## Output Files

| File | Description |
|------|-------------|
| `qc/` | FastQC quality reports |
| `covid.markdup.bam` | Final processed alignment |
| `covid.vcf.gz` | All raw variant calls |
| `covid.filtered.vcf.gz` | High-confidence variants, SNPs and indels (QUAL≥30 and DP≥10) |
| `covid.snps.vcf.gz` | ✅ Final high-confidence SNPs |
| `covid.consensus.fa` | ✅ Genome sequence of your sample, ready for lineage assignment |

---

## Quick Reference

```bash
# View your final SNPs without the header
bcftools view -H covid.snps.vcf.gz

# Count the SNPs
bcftools view -H covid.snps.vcf.gz | wc -l

# Get a summary report (number of SNPs, ts/tv ratio, etc.)
bcftools stats covid.snps.vcf.gz | grep "^SN"

# Check alignment statistics (% mapped, duplicates, etc.)
samtools flagstat covid.markdup.bam

# Deactivate the conda environment when you're done
conda deactivate
```

---

## Using Your Own Data

**1. Check how the library was made.** Search for your run on the [SRA website](https://www.ncbi.nlm.nih.gov/sra) and look at the *Library* section.

| Strategy / Selection | Likely type | What to do |
|---|---|---|
| WGS with RANDOM or RANDOM PCR | Shotgun | Use this pipeline as it is |
| AMPLICON, or selection PCR | Probably amplicon | Skip Step 7. Trim the primers after Step 6 with `samtools ampliconclip`, using the primer BED file for your kit |

Labels are sometimes wrong. If Step 7 marks most of your reads as duplicates, suspect amplicon data.

**2. Download a run from SRA** (install `sra-tools` first):

```bash
conda install -n bioset1 -c conda-forge -c bioconda sra-tools

prefetch SRR11140744
fasterq-dump --split-files SRR11140744
```

> The full version of this run has 503,344 read pairs, so its counts and depths will differ from those shown here.

**3. Set the ploidy for your organism.** Use `--ploidy 1` for viruses and bacteria. Leave it out for human data.

---

## Whats Next

- **Trimming:** If FastQC reports adapters or low-quality ends, trim the reads with [fastp](https://github.com/OpenGene/fastp) before Step 3
- **Annotation:** Use [snpEff](https://pcingola.github.io/SnpEff/) to label each SNP with its gene and predicted effect (synonymous, missense, stop-gain, etc.)
- **Lineage assignment:** Submit `covid.consensus.fa` to [Pangolin](https://cov-lineages.org/resources/pangolin.html) or [Nextclade](https://clades.nextstrain.org/)
- **Many samples:** Use [MultiQC](https://multiqc.info/) to combine the FastQC, samtools and bcftools reports into one page
- **Viewing the reads:** Load `ref.fa` and `covid.markdup.bam` into [IGV](https://igv.org/) to see the reads at each position

---

## License

MIT

Reads: Illumina data from NCBI BioProject PRJNA607948, small copies hosted by [nf-core/test-datasets](https://github.com/nf-core/test-datasets/tree/viralrecon).
