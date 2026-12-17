# Day 5: Quality Control of Raw Sequencing Data

Friday, 18 December 2026

**🎯 Goal:** Assess the quality of raw sequencing data and clean it before assembly  
**🛠️ Tools:** FastQC · Fastp · MultiQC

---

## 🧠 Concept: Why Do We Need Quality Control?

When a DNA sequencer produces reads, it isn't perfect. Think of it like OCR scanning a blurry photograph — some letters will be misread. 

## 1. Quality Drops Toward the End of a Read
Cause: As sequencing runs longer, some DNA strands in a cluster fall behind (phasing) or jump ahead (pre-phasing), while fluorescent dyes fade and the copying enzyme (polymerase) gets tired.

<img width="411" height="347" alt="5d2f0999-30d5-4064-80e8-b76ff9c8639f (1)" src="https://github.com/user-attachments/assets/6365bb2d-c7b7-48dc-aae9-6fcc11fa88aa" />

## 2. Adapter Sequences in Reads
Cause: DNA pieces were shorter than the read length (so the sequencer reads right past the DNA into the adapter) or adapters stuck to each other with no DNA insert in between (adapter dimers).

<img width="411" height="347" alt="5d2f0999-30d5-4064-80e8-b76ff9c8639f (2)" src="https://github.com/user-attachments/assets/d5c82ec5-4939-4f7e-8dc5-ffe6611dab26" />

## 3. Too Many Identical Reads (Duplicates)
Cause: PCR copying made extra copies of certain DNA pieces before sequencing, or overlapping spots on the flow cell were read as duplicates.

<img width="411" height="335" alt="5d2f0999-30d5-4064-80e8-b76ff9c8639f (3)" src="https://github.com/user-attachments/assets/da02a229-c75c-4696-9a6c-0c57963d2a65" />

## 4. Lots of G’s or N’s Near the End
Cause: In 2-color sequencing, "G" has no color signal; when light signals fade or fail, missing signals often get called as G or N (unknown base).

<img width="411" height="335" alt="5d2f0999-30d5-4064-80e8-b76ff9c8639f (4)" src="https://github.com/user-attachments/assets/66e5d35e-d6e5-4eec-abd6-206f2194e759" />

## 5. Uneven A, T, C, G at the Very Start
Cause: Enzymes used to cut or prime the DNA during library prep prefer certain starting bases.

<img width="411" height="318" alt="5d2f0999-30d5-4064-80e8-b76ff9c8639f (5)" src="https://github.com/user-attachments/assets/b52678ac-69df-42a8-a0bd-10a9340a2b9e" />

## 6. Wrong Length of Repeated Bases (Like AAAAA)
Cause: In pH-based or single-molecule sequencing, long stretches of the same base produce a strong signal that is harder to measure accurately, leading to extra or missing bases (indels).

<img width="411" height="318" alt="5d2f0999-30d5-4064-80e8-b76ff9c8639f (6)" src="https://github.com/user-attachments/assets/95d086be-62f2-40df-b256-97030c3da533" />

In sequencing, these errors show up as:

- **Low-quality base calls** at the ends of reads
- **Adapter contamination** — synthetic sequences from the library prep that got sequenced accidentally
- **Overrepresented sequences** — potential contamination or artefacts
- **GC bias** — uneven representation of certain nucleotides

> 🔑 **Key Insight:** Feeding garbage data into an assembler produces a garbage genome. QC is your first line of defense.

### What is a FASTQ file?

Each sequencing read is stored in **FASTQ format** — 4 lines per read:

```
@SRR123456.1 read description
ATCGATCGATCGATCGATCG         ← DNA sequence
+
IIIIIIIIIIIIIIIIIIIII         ← Quality scores (ASCII-encoded Phred scores)
```

**Phred Quality Score** tells you how confident the sequencer is about each base call:

| Phred Score | Accuracy | Error Rate |
|-------------|----------|------------|
| 10 | 90% | 1 in 10 |
| 20 | 99% | 1 in 100 |
| 30 | 99.9% | 1 in 1,000 |
| 40 | 99.99% | 1 in 10,000 |

> ✅ **Rule of thumb:** You want most bases to have Phred score ≥ 20 (Q20), ideally ≥ 30 (Q30).
---


## 📁 Required Input Files

| File | Format | Description |
|------|--------|-------------|
| `sample_R1.fastq` | FASTQ | Forward reads (Read 1) |
| `sample_R2.fastq` | FASTQ | Reverse reads (Read 2) — for paired-end data |

> 📥 **Get sample data:**
<img width="947" height="971" alt="Screenshot 2026-12-17 150857" src="https://github.com/user-attachments/assets/bc6945a6-4812-45cf-9dbc-ce6ecad7ac02" />

> Install the SRA-TOOLKIT (WGS of Mycobacterium tuberculosis: Sputum isolate)
>  ```bash
> conda install -c conda-forge -c bioconda sra-tools -y
>   ```
> # Download from SRA (requires sra-tools)
> ```bash
> prefetch SRR37582412
> fasterq-dump --split-files --progress SRR37582412	
> ```

## Rename the Files :

 ```bash
mv SRR37582412_1.fastq sample_R1.fastq
mv SRR37582412_2.fastq sample_R2.fastq
 ```

---

## 🔧 Tool : FastQC

### What is FastQC?
FastQC is a quality control tool that scans your FASTQ files and generates an **HTML report** with visual plots showing the quality of your data across multiple metrics.

### Verify installation of FastQC
```bash
# Verify
fastqc --version
```

### Run FastQC

```bash
# Create output directory
mkdir fastqc

# Run FastQC on both reads
fastqc \
    sample_R1.fastq \
    sample_R2.fastq \
    --outdir fastqc
```

```
# What each flag means:
# --outdir    : Where to save the HTML reports
# --threads   : Number of CPU cores to use (speeds things up)

```


### Understanding FastQC Output

After running, you'll find:
- `sample_R1_fastqc.html` — Open this in your browser!
- `sample_R1_fastqc.zip` — Raw data (used by MultiQC later)

  

**Key plots to look at:**

| Plot | What it shows | 🟢 Good | 🔴 Bad |
|------|---------------|---------|--------|
| Per Base Sequence Quality | Quality across read length | All green (Q>28) | Red/orange at ends |
| Per Sequence Quality Scores | Distribution of average quality | Peak at Q>30 | Peak at Q<20 |
| Adapter Content | Adapter contamination | Flat lines near 0% | Rising curves |
| Per Base N Content | Unknown bases | Near 0% | Any significant % |

> 💡 **Don't panic at red marks!** FastQC uses general thresholds. Low quality at 3' ends is normal and will be trimmed by Fastp.

---

## 🔧 Tool : MultiQC

### What is MultiQC?
MultiQC aggregates QC results from **multiple samples and tools** into a single beautiful HTML report. Instead of opening 10 individual FastQC reports, you get one interactive dashboard.

### Install MultiQC
```bash
multiqc --version
```

### Run MultiQC

```bash
mkdir -p multiqc

# Run MultiQC on ALL results directories
# It will find FastQC, Fastp, and other compatible outputs automatically
multiqc \
    fastqc \
    --outdir multiqc
```

```
# Flag explanations:
# (input dirs)    : MultiQC searches these for recognized output files
# --outdir        : Where to save the report

```

> 💡 **Pro tip:** You can simply run `multiqc .` from your project directory and it will find everything automatically!

---

## 🔧 Tool : Fastp

### What is Fastp?
Fastp is an **all-in-one** FASTQ preprocessor that:
1. Trims low-quality bases from read ends
2. Removes adapter sequences
3. Filters out reads that are too short after trimming
4. Generates its own QC report

> 🚀 **Why Fastp over Trimmomatic?** Fastp is faster, has automatic adapter detection, and gives you a combined HTML report.

### Install Fastp
```bash
# Verify
fastp --version
```

### Run Fastp

```bash
mkdir -p fastp
cd fastp

fastp \
    --in1 sample_R1.fastq \
    --in2 sample_R2.fastq \
    --out1 fastp/clean_R1.fastq \
    --out2 fastp/clean_R2.fastq \
    --html fastp/fastp_report.html \
    --json fastp/fastp_report.json \
    --trim_front1 10 \
    --trim_front2 10 \
    --qualified_quality_phred 20 \
    --length_required 35 \
    --cut_right \
    --cut_right_window_size 4 \
    --cut_right_mean_quality 20 \
    --trim_poly_g \
    --poly_g_min_len 10 \
    --trim_poly_x \
    --poly_x_min_len 10 \
    --n_base_limit 5 \
    --detect_adapter_for_pe \
    --correction \
    --thread 2
```

```
# Flag explanation
# --in1 / --in2              : Input paired-end FASTQ files (Read 1 and Read 2)
# --out1 / --out2            : Output cleaned FASTQ files (.fastq.gz writes compressed output)
# --html / --json            : Report output formats (HTML = visual report, JSON = machine-readable stats)
# --trim_front1 / --trim_front2 : Trim N bases from the 5' start of Read 1 and Read 2 (e.g., 10 bp to remove start bias)
# --qualified_quality_phred  : Minimum base Phred quality threshold (Q20 = 99% accuracy / 1% error rate)
# --length_required          : Discard reads shorter than 35 bp after trimming
# --cut_right                : Enable sliding-window quality trimming starting from the 3' end
# --cut_right_window_size    : Window size of 4 bases for the 3' sliding scan
# --cut_right_mean_quality   : Cut when the sliding window's mean quality drops below Q20
# --trim_poly_g              : Trim poly-G tails (common in 2-color sequencing like NextSeq/NovaSeq)
# --poly_g_min_len           : Minimum length of poly-G tail (10+ consecutive Gs) to trim
# --trim_poly_x              : Trim poly-X tails (runs of identical bases like poly-A, poly-C, or poly-T)
# --poly_x_min_len           : Minimum length of homopolymer tail (10+ consecutive identical bases) to trim
# --n_base_limit             : Discard reads containing more than 5 ambiguous ('N') bases
# --detect_adapter_for_pe    : Automatically detect and remove adapter sequences for paired-end reads
# --correction               : Correct mismatched bases in overlapping read regions using consensus
# --thread                   : Number of CPU threads to use


```

<img width="864" height="1152" alt="image" src="https://github.com/user-attachments/assets/0adc8ae6-0da3-41a3-bd48-b8dab4f3259a" />


### What does Fastp output?

```
fastp/
├── clean_R1.fastq   ← Your cleaned reads (USE THESE GOING FORWARD)
├── clean_R2.fastq   ← Your cleaned reads
├── fastp_report.html   ← Visual report
└── fastp_report.json   ← Machine-readable stats (used by MultiQC)
```

**Check the summary statistics in the HTML report:**

| Metric | What it means | Target |
|--------|---------------|--------|
| Reads passed filter | % reads kept after QC | >80% |
| Q20 rate | % bases with quality ≥ 20 | >95% |
| Q30 rate | % bases with quality ≥ 30 | >85% |
| GC content | Should match expected for organism | Species-specific |

---


## 📊 Expected Output After Session 2A

```
├── fastp/
│   ├── clean_R1.fastq       ← ✅ Clean reads for assembly
│   ├── clean_R2.fastq       ← ✅ Clean reads for assembly
│   └── fastp_report.html
└── multiqc/
    └── multiqc_report.html     ← ✅ Combined report
```

---

## ✅ QC Checklist Before Moving to Assembly

- [ ] FastQC shows no adapter contamination in clean reads
- [ ] Per Base Sequence Quality shows green/yellow (no red)
- [ ] >80% reads passed Fastp filtering
- [ ] Q30 rate >85%
- [ ] You have `clean_R1.fastq` and `clean_R2.fastq` ready

---

## Test DATA 
```
wget https://github.com/igibworks/skill-workshop-dec-2026/raw/refs/heads/main/18th_Quality_Control/easy_R1.fastq

wget https://github.com/igibworks/skill-workshop-dec-2026/raw/refs/heads/main/18th_Quality_Control/easy_R2.fastq
```

## 🚨 Common Errors & Fixes

| Error | Likely Cause | Fix |
|-------|--------------|-----|
| `java.lang.OutOfMemoryError` in FastQC | Not enough RAM | Add `--memory 4096` flag |
| `Failed to open file` | Wrong file path | Use `ls` to check file exists |
| Very few reads passing Fastp | QC settings too strict | Lower `--qualified_quality_phred` to 15 |
| MultiQC report is empty | Wrong input directory | Check paths with `ls results/` |

---
