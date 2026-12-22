# Day 6: Genome Assembly and Quality Assessment

*Monday, 21 December 2026*

## Contents

1. [What is genome assembly?](#1-what-is-genome-assembly)
2. [Setu: viral genome assembly](#2-setu-viral-genome-assembly)
3. [SPAdes: de novo assembly](#3-spades-de-novo-assembly)
4. [QUAST: contiguity](#4-quast-contiguity)
5. [BUSCO: completeness](#5-busco-completeness)
6. [RagTag: scaffolding](#6-ragtag-scaffolding)
7. [Interpreting your results](#7-interpreting-your-results)
8. [Common errors and fixes](#8-common-errors-and-fixes)

**Workflow**

```text
Raw reads (.fastq)
    ↓  FastQC → fastp → MultiQC
Clean reads
    ↓  SPAdes / Setu
Draft assembly
    ↓  QUAST → BUSCO
Assembly assessment
    ↓  RagTag
Scaffolded genome assembly
```

---

## 1. What is genome assembly?

Imagine you take a book, shred it into millions of tiny paper strips (each 150–300 characters long), and then try to reconstruct the original text by finding overlapping strips. That's essentially what genome assembly does!

A DNA sequencer produces millions of short reads. The assembler's job is to:

1. Find overlapping reads
2. Merge them into longer sequences called **contigs**
3. Optionally order and orient contigs into **scaffolds**

### Two main assembly approaches

| Approach | How it works | Best for |
|---|---|---|
| Overlap-Layout-Consensus (OLC) | Finds all pairwise overlaps between reads | Long reads (PacBio, Nanopore) |
| **De Bruijn Graph (DBG)**, today's method | Breaks reads into k-mers, builds a graph | Short reads (Illumina) |

### What is a De Bruijn graph?

SPAdes uses this approach. Here's the core idea:

1. Every read is broken into **k-mers** (substrings of length k)
2. These k-mers are nodes in a graph
3. Edges connect k-mers that overlap by k-1 bases
4. Finding a path through this graph = reconstructing the genome

```text
Read: ATCGATCG
k=4 → ATCG → TCGA → CGAT → GATC → ATCG

Graph path:
ATCG → TCGA → CGAT → GATC → ATCG
          ↓
    Contig: ATCGATCG
```

> [!IMPORTANT]
> Choosing the right k-mer size (k) is critical. Too small = too many connections (tangled graph). Too large = gaps where coverage is low.

### Key terminology

| Term | Definition |
|---|---|
| **k-mer** | A substring of length k (e.g. `ATCG` is a 4-mer) |
| **Contig** | A contiguous assembled sequence with no gaps |
| **Scaffold** | Contigs joined with estimated gaps (Ns) using paired-end info |
| **Coverage / depth** | Average number of reads covering each base of the genome |
| **N50** | The length L such that 50% of the assembly is in contigs ≥ L |

### What makes a good assembly?

```text
Poor assembly:          Good assembly:
████ ██ █ ██ ████       ████████████████████
(many short contigs)    (few long contigs)

Contigs = 5,000         Contigs = 10
```

### Required input files

| File | Format | Description |
|---|---|---|
| `clean_R1.fastq` | FASTQ | Cleaned forward reads |
| `clean_R2.fastq` | FASTQ | Cleaned reverse reads |

---

## 2. Setu: viral genome assembly

Setu is a pipeline specifically designed for viral genome assembly. It wraps multiple tools into a streamlined workflow optimized for:

- High mutation rate viral genomes
- Mixed infection (quasi-species)
- Reference-guided and de novo assembly

> [!NOTE]
> **Why a special pipeline for viruses?** Viral genomes are small (few kb to a few hundred kb) but can have very high mutation rates. Standard assembly pipelines may miss low-frequency variants.

### Step 1: Install Setu and its dependencies

```bash
# Create a working folder for today
mkdir -p day6
cd day6

# Create the setu environment with all its tools
conda create -y -n setu --override-channels -c conda-forge -c bioconda \
    python=3.7 trimmomatic=0.39 bwa=0.7.17 samtools=1.6 bedtools=2.30.0 \
    spades=3.15.5 ragout=2.3 quast=5.2.0 r-base=4.1 r-reshape \
    nextclade=2.14.0 bc ncurses

# Download Setu
git clone https://github.com/jnarayan81/setu.git
```

### Step 2: Get sample data

Install sra-tools in its own environment:

```bash
conda create -y -n sra --override-channels -c conda-forge -c bioconda sra-tools
```

Download the reads from SRA and rename them:

```bash
conda activate sra
mkdir -p reads
fasterq-dump --split-files --progress -O reads SRR11945456

mv reads/SRR11945456_1.fastq reads/setu_R1.fastq
mv reads/SRR11945456_2.fastq reads/setu_R2.fastq
```

> [!WARNING]
> Keep the reads outside the `setu` folder. Setu moves FASTQ files from its own folder into the output folder, which is deleted on the next run.

### Step 3: Run Setu (reference-guided viral assembly)

```bash
conda activate setu
cd setu
./setu.sh -k yes -m pe -t 2 -r ../reads/setu_R1.fastq,../reads/setu_R2.fastq -f on -o ../setu_output
cd ..
```

| Flag | Meaning |
|---|---|
| `-r` | Input clean reads (R1,R2 with no space after the comma) |
| `-o` | Output directory |
| `-t` | CPU threads |
| `-m` | Mode (`pe` = paired-end) |
| `-k` | Keep files (required) |
| `-f` | `on` = overwrite the output directory |

### Step 4: Check the Setu results

```bash
cat setu_output/final_output/report.tsv
head -3 setu_output/final_output/setu_scaffolds.fasta
```

---

## 3. SPAdes: de novo assembly

SPAdes (St. Petersburg genome assembler) is one of the most popular genome assemblers for:

- Bacterial genomes
- Viral genomes
- Metagenomes
- Single-cell sequencing data

It uses a **multi-k-mer De Bruijn graph** approach: it runs the assembly at multiple k-mer sizes and combines the results.

### Step 1: Verify SPAdes

SPAdes is already in the `setu` environment.

```bash
conda activate setu
spades.py --version
```

### Step 2: Run a basic assembly

Run this from the `day6` folder, with `clean_R1.fastq` and `clean_R2.fastq` copied into it.

```bash
spades.py \
    -1 clean_R1.fastq \
    -2 clean_R2.fastq \
    -o spades_out \
    --threads 2 \
    --memory 8 \
    --cov-cutoff auto

# Copy the final assembly here for the next steps
cp spades_out/scaffolds.fasta .
```

| Flag | Meaning |
|---|---|
| `-1` / `-2` | Paired-end read files (R1 and R2) |
| `-o` | Output directory |
| `--threads` | Number of CPU cores |
| `--memory` | Max RAM in gigabytes |
| `--cov-cutoff auto` | Automatically remove low-coverage (likely error) contigs |
| `--careful` | Optional: reduce mismatches (slower but more accurate for viruses) |

### SPAdes output files

```text
spades_out/
├── scaffolds.fasta                     ← Primary output, use this!
├── contigs.fasta                       ← Contigs before scaffolding
├── assembly_graph_with_scaffolds.gfa   ← Assembly graph (view in Bandage)
├── spades.log                          ← Full log (check here if errors occur)
└── K21/ K33/ K55/ K77/                 ← Per k-mer assembly results
```

> [!TIP]
> Use `scaffolds.fasta` as your final assembly for downstream analysis.

### Understanding SPAdes contig names

```text
>NODE_1_length_45231_cov_85.3
      │        │         └─ Average coverage depth
      │        └─ Length in base pairs
      └─ Node number (1 = longest contig)
```

### Tips for better SPAdes assemblies

| Situation | Recommendation |
|---|---|
| Viral genome (<1 Mb) | Use `--careful` mode |
| High coverage (>100x) | Try `--cov-cutoff auto` |
| Poor assembly (many contigs) | Check read quality; try different k values with `-k 21,33,55,77` |
| Metagenomic sample | Replace `spades.py` with `metaspades.py` |

### Step 3: Quick assembly check

```bash
# Count number of contigs/scaffolds
grep -c ">" scaffolds.fasta

# View the longest contigs
grep ">" scaffolds.fasta | head -20
```

### Expected output so far

```text
day6/
├── setu_output/final_output/
│   └── setu_scaffolds.fasta    ← Setu viral assembly
└── spades_out/
    └── scaffolds.fasta         ← SPAdes assembly (use this)
```

---

## Why assess assembly quality?

Assembling reads into contigs doesn't mean you're done. Your assembly may have:

- **Fragmentation:** the genome is broken into thousands of tiny pieces
- **Incompleteness:** large parts of the genome are missing
- **Contamination:** sequences from other organisms (bacteria, human, etc.)

Quality assessment (QA) checks for these problems before you trust your assembly for downstream analyses like gene prediction or variant calling.

| Pillar | Tool | Question |
|---|---|---|
| Contiguity | QUAST | How fragmented is it? |
| Completeness | BUSCO | Are expected genes present? |

---

## 4. QUAST: contiguity

QUAST (Quality Assessment Tool for Genome Assemblies) measures the contiguity of your assembly. It answers:

- How fragmented is the assembly? (fewer contigs = better)
- How long are the contigs? (longer = better)
- If given a reference: where are the misassemblies?

### Step 1: Verify QUAST

QUAST is already in the `setu` environment.

```bash
conda activate setu
quast.py --version
```

### N50: the most important metric

Imagine laying all your contigs end-to-end from longest to shortest. N50 is the length of the contig where you've covered 50% of the total assembly.

```text
Contig lengths: [50000, 30000, 20000, 15000, 10000, 5000, 3000...]
Total assembly = 200,000 bp
50% of total   = 100,000 bp

Cumulative:
50000                  →  25%
50000 + 30000 =  80000 →  40%
80000 + 20000 = 100000 →  50%   ← N50 = 20,000 bp
```

If N50 equals the genome size, you have a perfect single-contig assembly.

### Step 2: Run QUAST

```bash
mkdir -p quast

quast.py \
    scaffolds.fasta \
    --output-dir quast \
    --threads 2
```

| Argument | Meaning |
|---|---|
| `scaffolds.fasta` | Your assembled genome (from SPAdes) |
| `--output-dir` | Where to save results |
| `--threads` | CPU threads |

### QUAST output files

```text
quast/
├── report.html    ← Open this in your browser!
├── report.txt     ← Plain text summary
├── report.tsv     ← Tab-separated (import to Excel)
└── icarus.html    ← Interactive contig browser
```

### Reading the QUAST report

| Metric in `report.txt` | How to read it |
|---|---|
| `# contigs (>= 0 bp)` | Total contigs (lower = better) |
| `# contigs (>= 1000 bp)` | Contigs >1 kb (more meaningful) |
| `Total length` | Should match expected genome size |
| `Largest contig` | Longest single contig |
| `N50` | Most important! (higher = better) |

---

## 5. BUSCO: completeness

BUSCO (Benchmarking Universal Single-Copy Orthologs) assesses genome completeness by checking for genes that are expected to be present in every species of a given lineage.

**The logic:** if your genome assembly is complete, it should contain nearly all the genes that evolution has conserved across that group of organisms.

> [!IMPORTANT]
> BUSCO doesn't just count how much sequence is assembled. It checks if biologically important genes are present and intact.

### BUSCO categories

| Category | Symbol | Meaning |
|---|---|---|
| Complete, single-copy | `S` | Present once |
| Complete, duplicated | `D` | Present, but duplicated (possible contamination or polyploidy) |
| Fragmented | `F` | Partially present (assembly gaps?) |
| Missing | `M` | Not found (incomplete assembly) |

`C` (complete) is the total of `S` and `D`.

```text
Good:  C:98.2% [S:97.8%, D:0.4%], F:0.5%, M:1.3%
Poor:  C:45.3% [S:44.9%, D:0.4%], F:8.2%, M:46.5%   ← Only 45% of expected genes found
```

### Step 1: Install BUSCO

```bash
conda create -y -n busco --override-channels -c conda-forge -c bioconda busco=5
conda activate busco
busco --version
```

### Step 2: Choose the right lineage database

```bash
busco --list-datasets
```

| Lineage | Use for |
|---|---|
| `bacteria_odb10` | Bacterial genomes |
| `fungi_odb10` | Fungal genomes |
| `metazoa_odb10` | Animals (broad) |
| `viridiplantae_odb10` | Plants |
| `eukaryota_odb10` | All eukaryotes (broadest) |

> [!NOTE]
> Viruses don't have a standard BUSCO lineage. BUSCO is mainly used for larger genomes.

### Step 3: Run BUSCO

```bash
mkdir -p busco_downloads

busco \
    --in scaffolds.fasta \
    --out busco_results \
    --mode genome \
    --lineage_dataset bacteria_odb10 \
    --cpu 2 \
    --download_path ./busco_downloads
```

| Flag | Meaning |
|---|---|
| `--in` | Input assembly (FASTA) |
| `--out` | Output folder name (created inside `--out_path`) |
| `--out_path` | Optional: parent directory for output |
| `--mode` | `genome` (assembly), `transcriptome` or `proteins` |
| `--lineage_dataset` | Which BUSCO database to use |
| `--cpu` | Number of CPU threads |
| `--download_path` | Where to cache downloaded databases |

### BUSCO output files

```text
busco_results/
├── short_summary.specific.bacteria_odb10.busco_results.txt   ← Key results
├── run_bacteria_odb10/
│   ├── full_table.tsv           ← Status of each individual BUSCO gene
│   └── missing_busco_list.tsv   ← List of missing genes
└── logs/
    └── busco.log
```

---

## 6. RagTag: scaffolding

RagTag performs contig scaffolding: it uses a reference genome to order, orient, and join your contigs into longer scaffolds (chromosome-level assemblies).

Think of it like this: you've assembled puzzle pieces (contigs), but they're all randomly scattered. RagTag uses a "solved puzzle picture" (the reference genome) to figure out where each piece goes.

```text
Before RagTag (unordered contigs):
[Contig_5]  [Contig_1]  [Contig_8]  [Contig_3]  [Contig_2]

After RagTag (ordered scaffolds based on reference):
[Contig_1]----[Contig_3]--------[Contig_5]
                         ↑ gaps filled with Ns
```

### RagTag modules

| Module | What it does |
|---|---|
| `scaffold` | Orders/orients contigs using a reference |
| `patch` | Fills gaps in an assembly using another assembly |
| `merge` | Merges two assemblies |
| `correct` | Corrects misassemblies using a reference |

### Step 1: Install RagTag

```bash
conda create -y -n ragtag --override-channels -c conda-forge -c bioconda ragtag
conda activate ragtag
ragtag.py --version
```

### Step 2: Download the MTB reference genome

```bash
wget https://github.com/igibworks/skill-workshop-dec-2026/raw/refs/heads/main/21st_Genome_Assembly/MTB.fna
```

### Step 3: Run RagTag scaffold

```bash
mkdir -p ragtag

ragtag.py scaffold \
    MTB.fna \
    scaffolds.fasta \
    -o ragtag \
    -t 2
```

| Argument | Meaning |
|---|---|
| `scaffold` | Module to use |
| `MTB.fna` | Reference genome to scaffold against |
| `scaffolds.fasta` | Your query assembly (from SPAdes) |
| `-o` | Output directory |
| `-t` | CPU threads |
| `-u` | Optional: add a suffix to unplaced sequence names |

### RagTag output files

```text
ragtag/
├── ragtag.scaffold.fasta            ← Scaffolded assembly
├── ragtag.scaffold.stats            ← Scaffolding statistics
├── ragtag.scaffold.agp              ← Assembly coordinates (AGP format)
└── ragtag.scaffold.confidence.txt   ← Confidence scores
```

### Step 4: Read the RagTag stats

```bash
cat ragtag/ragtag.scaffold.stats
```

| Column | Meaning |
|---|---|
| `placed_sequences` | Contigs successfully placed |
| `placed_bp` | Total bases placed |
| `unplaced_sequences` | Contigs that couldn't be placed (might be contamination or novel) |
| `unplaced_bp` | Total bases not placed |
| `gap_bp` | Total gap bases (Ns) inserted |
| `gap_sequences` | Number of gaps inserted |

### Step 5: Re-run QUAST on the scaffolded assembly

This runs QUAST on both assemblies at once, so you can compare them:

```bash
conda activate setu

quast.py \
    ragtag/ragtag.scaffold.fasta \
    scaffolds.fasta \
    --output-dir quast_comparison \
    --threads 2
```

---

## 7. Interpreting your results

| Metric | Tool | Poor | Acceptable | Good | Excellent |
|---|---|---|---|---|---|
| N50 | QUAST | <10 kb | 10–100 kb | 100 kb–1 Mb | >1 Mb |
| BUSCO complete | BUSCO | <50% | 50–80% | 80–95% | >95% |
| Contigs placed | RagTag | <50% | 50–80% | 80–95% | >95% |

---

## 8. Common errors and fixes

| Error | Likely cause | Fix |
|---|---|---|
| QUAST: No contigs > min length | Assembly is very fragmented | Lower `--min-contig` to 200 |
| BUSCO: Database not found | First run, downloading | Wait for download; check internet |
| BUSCO: Very low completeness for virus | Viral genomes not in BUSCO | This is expected; use QUAST genome fraction instead |
| RagTag: No valid alignments | Query and reference too different | Check you're using the right reference species |
| RagTag: All contigs unplaced | Reference genome mismatch | Verify reference is the same organism |

---

🎉 **Congratulations!** You've completed the full genome assembly pipeline.
