Day 6: Genome Assembly and Quality Assessment
Monday, 21 December 2026

🧠 Concept: What Is Genome Assembly?
Imagine you take a book, shred it into millions of tiny paper strips (each 150–300 characters long), and then try to reconstruct the original text by finding overlapping strips.

That's essentially what genome assembly does!

A DNA sequencer produces millions of short reads. The assembler's job is to:

Find overlapping reads
Merge them into longer sequences called contigs
Optionally order and orient contigs into scaffolds
Two Main Assembly Approaches
Approach	How it works	Best for
Overlap-Layout-Consensus (OLC)	Finds all pairwise overlaps between reads	Long reads (PacBio, Nanopore)
De Bruijn Graph (DBG)	Breaks reads into k-mers, builds a graph	Short reads (Illumina) ← Today's method
What is a De Bruijn Graph?
SPAdes uses this approach. Here's the core idea:

Every read is broken into k-mers (substrings of length k)
These k-mers are nodes in a graph
Edges connect k-mers that overlap by k-1 bases
Finding a path through this graph = reconstructing the genome
Read: ATCGATCG
k=4 → ATCG → TCGA → CGAT → GATC → ATCG

Graph path:
ATCG → TCGA → CGAT → GATC → ATCG
          ↓
    Contig: ATCGATCG ✅
🔑 Key Insight: Choosing the right k-mer size (k) is critical. Too small = too many connections (tangled graph). Too large = gaps where coverage is low.

Key Terminology
Term	Definition
k-mer	A substring of length k (e.g., ATCG is a 4-mer)
Contig	A contiguous assembled sequence with no gaps
Scaffold	Contigs joined with estimated gaps (Ns) using paired-end info
Coverage/Depth	Average number of reads covering each base of the genome
N50	The length L such that 50% of the assembly is in contigs ≥ L
What Makes a Good Assembly?
Poor Assembly:          Good Assembly:
████ ██ █ ██ ████       ████████████████████
(many short contigs)    (few long contigs)

Contigs = 5,000         Contigs = 10
📁 Required Input Files
File	Format	Description
clean_R1.fastq	FASTQ	
clean_R2.fastq	FASTQ	
🔧 Tool : Setu (Viral Genome Assembly Pipeline)
What is Setu?
Setu is a pipeline specifically designed for viral genome assembly. It wraps multiple tools into a streamlined workflow optimized for:

High mutation rate viral genomes
Mixed infection (quasi-species)
Reference-guided and de novo assembly
🦠 Why a special pipeline for viruses? Viral genomes are small (few kb to a few hundred kb) but can have very high mutation rates. Standard assembly pipelines may miss low-frequency variants.

Install Setu and its dependencies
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
📥 Get sample data:

Install sra-tools in its own environment
conda create -y -n sra --override-channels -c conda-forge -c bioconda sra-tools
Download from SRA into a reads folder (keep the reads outside the setu folder)
conda activate sra
mkdir -p reads
fasterq-dump --split-files --progress -O reads SRR11945456
Rename the Files :
mv reads/SRR11945456_1.fastq reads/setu_R1.fastq
mv reads/SRR11945456_2.fastq reads/setu_R2.fastq
Run Setu (Reference-Guided Viral Assembly)
conda activate setu
cd setu
./setu.sh -k yes -m pe -t 2 -r ../reads/setu_R1.fastq,../reads/setu_R2.fastq -f on -o ../setu_output
cd ..
# Flag explanations:
# -r  : Input clean reads
# -o  : Output directory
# -t  : CPU threads
# -m  : mode (pe = paired-end)
# -k  : Keep files (required)
# -f  : on = overwrite the output directory
Check the Setu results
cat setu_output/final_output/report.tsv
head -3 setu_output/final_output/setu_scaffolds.fasta
🔧 Tool : SPAdes
What is SPAdes?
SPAdes (St. Petersburg genome assembler) is one of the most popular genome assemblers for:

Bacterial genomes
Viral genomes
Metagenomes
Single-cell sequencing data
It uses a multi-k-mer De Bruijn Graph approach — running the assembly at multiple k-mer sizes and combining results.

Install SPAdes
# SPAdes is already in the setu environment
conda activate setu
# Verify
spades.py --version
Run SPAdes — Basic Assembly
# Run this from the day6 folder, with clean_R1.fastq and clean_R2.fastq copied into it
spades.py \
    -1 clean_R1.fastq  \
    -2 clean_R2.fastq  \
    -o spades_out \
    --threads 2 \
    --memory 8 \
    --cov-cutoff auto
# Copy the final assembly here for the next steps
cp spades_out/scaffolds.fasta .
# Flag explanations:
# -1 / -2         : Paired-end read files (R1 and R2)
# -o              : Output directory
# --threads       : Number of CPU cores
# --memory        : Max RAM in gigabytes
# Additional flags:
# --careful       : Reduce mismatches (slower but more accurate for viruses)
# --cov-cutoff auto : Automatically remove low-coverage (likely error) contigs
SPAdes Output Files
spades_out
├── scaffolds.fasta          ← ✅ Primary output — use this!
├── contigs.fasta            ← Contigs before scaffolding
├── assembly_graph_with_scaffolds.gfa ← Assembly graph (view in Bandage)
├── spades.log               ← Full log (check here if errors occur)
└── K21/ K33/ K55/ K77/      ← Per k-mer assembly results
🔑 Use scaffolds.fasta as your final assembly for downstream analysis.

Understanding SPAdes Contig Names
Each sequence in the output has a name like:

>NODE_1_length_45231_cov_85.3
       │         │          └─ Average coverage depth
       │         └─ Length in base pairs
       └─ Node number (1 = longest contig)
🎯 Tips for Better SPAdes Assemblies
Situation	Recommendation
Viral genome (<1 Mb)	Use --careful mode
High coverage (>100x)	Try --cov-cutoff auto
Poor assembly (many contigs)	Check read quality; try different k values with -k 21,33,55,77
Metagenomic sample	Replace spades.py with metaspades.py
📊 Quick Assembly Stats Check
Before moving on, do a quick sanity check:

# Count number of contigs/scaffolds
grep -c ">" scaffolds.fasta
# View the longest contigs
grep ">" scaffolds.fasta | head -20
📊 Expected Output After Session 2B-i
day6/
├── setu_output/final_output/
│   └── setu_scaffolds.fasta         ← Setu viral assembly
└── spades_out/
    └── scaffolds.fasta         ← ✅ SPAdes assembly (use this)
🧠 Concept: Why Assess Assembly Quality?
Assembling reads into contigs doesn't mean you're done. Your assembly have:

❌ Fragmentation — the genome is broken into thousands of tiny pieces
❌ Incompleteness — large parts of the genome are missing
❌ Contamination — sequences from other organisms (bacteria, human, etc.)
Quality Assessment (QA) checks all of these problems before you trust your assembly for downstream analyses like gene prediction or variant calling.

The Pillars of Assembly QA
Assembly Quality

        Contiguity ──── QUAST  (how fragmented is it?)
        Completeness ── BUSCO  (are expected genes present?)
 
🔧 Tool 1: QUAST
What is QUAST?
QUAST (Quality Assessment Tool for Genome Assemblies) measures the contiguity of your assembly. It answers:

How fragmented is the assembly? (fewer contigs = better)
How long are the contigs? (longer = better)
If given a reference: Where are the misassemblies?
Verify installation of QUAST
# QUAST is already in the setu environment
conda activate setu
# Verify
quast.py --version
Understanding Key QUAST Metrics
N50 — The Most Important Metric
Imagine laying all your contigs end-to-end from longest to shortest. N50 is the length of the contig where you've covered 50% of the total assembly.

Contig lengths: [50000, 30000, 20000, 15000, 10000, 5000, 3000...]
Total assembly = 200,000 bp
50% of total  = 100,000 bp

Cumulative:
50000 bp ──── (25%)
50000 + 30000 = 80000 bp ──── (40%)
80000 + 20000 = 100000 bp ──── (50%) ← N50 = 20,000 bp ✅
N50 Interpretation	Meaning
N50 = genome size	Perfect single contig assembly
Run QUAST
mkdir -p quast

quast.py \
    scaffolds.fasta \
    --output-dir quast \
    --threads 2
# Flag explanations:
# scaffolds.fasta     : Your assembled genome (from SPAdes)
# --output-dir        : Where to save results
# --threads           : CPU threads
QUAST Output Files
quast/
├── report.html         ← ✅ Open this in your browser!
├── report.txt          ← Plain text summary
├── report.tsv          ← Tab-separated (import to Excel)
└── icarus.html         ← Interactive contig browser
Reading the QUAST Report
Key metrics to check in report.txt:

# contigs (>= 0 bp)          ← Total contigs (lower = better)
# contigs (>= 1000 bp)       ← Contigs >1kb (more meaningful)
Total length                  ← Should match expected genome size
Largest contig                ← Longest single contig
N50                           ← Most important! (higher = better)
🔧 Tool 2: BUSCO
What is BUSCO?
BUSCO (Benchmarking Universal Single-Copy Orthologs) assesses genome completeness by checking for the presence of genes that are expected to be present in every species of a given lineage.

The logic: If your genome assembly is complete, it should contain nearly all the genes that evolution has conserved across that group of organisms.

🔑 Key Insight: BUSCO doesn't just count how much sequence is assembled — it checks if biologically important genes are present and intact.

BUSCO Categories
For each universal single-copy gene, BUSCO classifies it as:

Category	Symbol	Meaning
Complete Single-Copy	C:S	Present once ✅
Complete Duplicated	C:D	Present, but duplicated (possible contamination or polyploidy) ⚠️
Fragmented	F	Partially present (assembly gaps?) ⚠️
Missing	M	Not found (incomplete assembly) ❌
A good BUSCO result looks like:

C:98.2% [S:97.8%, D:0.4%], F:0.5%, M:1.3%
A poor BUSCO result looks like:

C:45.3% [S:44.9%, D:0.4%], F:8.2%, M:46.5%
← Only 45% of expected genes found! Very incomplete assembly.
Install BUSCO
conda create -y -n busco --override-channels -c conda-forge -c bioconda busco=5
conda activate busco
# Verify
busco --version
Choose the Right BUSCO Lineage Database
BUSCO has different gene databases for different organism groups:

# List available lineages
busco --list-datasets
# Common lineages:
# bacteria_odb10    ← Bacterial genomes
# fungi_odb10       ← Fungal genomes
# metazoa_odb10     ← Animals (broad)
# viridiplantae_odb10 ← Plants
# eukaryota_odb10   ← All eukaryotes (broadest)
# NOTE: Viruses don't have a standard BUSCO lineage
#       BUSCO is mainly used for larger genomes
Run BUSCO
mkdir -p busco_downloads

busco \
    --in scaffolds.fasta \
    --out busco_results \
    --mode genome \
    --lineage_dataset bacteria_odb10 \
    --cpu 2 \
    --download_path ./busco_downloads

# Flag explanations:
# --in              : Input assembly (FASTA)
# --out             : Output folder name (created inside --out_path)
# --out_path        : Parent directory for output
# --mode            : genome (assembly), transcriptome, or proteins
# --lineage_dataset : Which BUSCO database to use
# --cpu             : Number of CPU threads
# --download_path   : Where to cache downloaded databases
BUSCO Output
busco_results/
├── short_summary.specific.bacteria_odb10.busco_results.txt  ← ✅ Key results
├── run_bacteria_odb10/
│   ├── full_table.tsv       ← Status of each individual BUSCO gene
│   └── missing_busco_list.tsv ← List of missing genes
└── logs/
    └── busco.log
🔧 Tool 3: RagTag
What is RagTag?
RagTag performs contig scaffolding — it uses a reference genome to order, orient, and join your contigs into longer scaffolds (chromosome-level assemblies).

Think of it like: You've assembled puzzle pieces (contigs), but they're all randomly scattered. RagTag uses a "solved puzzle picture" (reference genome) to figure out where each piece goes.

Before RagTag (unordered contigs):
[Contig_5]  [Contig_1]  [Contig_8]  [Contig_3]  [Contig_2]

After RagTag (ordered scaffolds based on reference):
[Contig_1]----[Contig_3]--------[Contig_5]
                     ↑ gaps filled with Ns
RagTag Modules
Download the MTB reference genome sequence:

wget https://github.com/igibworks/skill-workshop-dec-2026/raw/refs/heads/main/21st_Genome_Assembly/MTB.fna 
Module	What it does
scaffold	Orders/orients contigs using a reference
patch	Fills gaps in an assembly using another assembly
merge	Merges two assemblies
correct	Corrects misassemblies using a reference
Install RagTag
conda create -y -n ragtag --override-channels -c conda-forge -c bioconda ragtag
conda activate ragtag
# Verify
ragtag.py --version
Run RagTag Scaffold
mkdir -p ragtag

ragtag.py scaffold \
    MTB.fna \
    scaffolds.fasta \
    -o ragtag \
    -t 2 
# Flag explanations:
# scaffold          : Module to use
# MTB.fna           : Reference genome to scaffold against
# scaffolds.fasta   : Your query assembly (from SPAdes)
# -o                : Output directory
# -t                : CPU threads
# -u                : Add unplaced contigs to output (don't discard them)
RagTag Output Files
ragtag/
├── ragtag.scaffold.fasta       ← ✅ Scaffolded assembly
├── ragtag.scaffold.stats       ← Scaffolding statistics
├── ragtag.scaffold.agp         ← Assembly coordinates (AGP format)
└── ragtag.scaffold.confidence.txt ← Confidence scores per scaffold
Reading RagTag Stats
cat ragtag/ragtag.scaffold.stats
# Example output:
placed_sequences = 245         ← Contigs successfully placed
unplaced_sequences = 12        ← Contigs couldn't be placed (might be contamination or novel)
gap_between_placed_seqs = 89   ← Number of gaps (Ns) inserted
Re-run QUAST on Scaffolded Assembly
After RagTag, compare the scaffolded assembly to your original:

conda activate setu
quast.py \
    ragtag/ragtag.scaffold.fasta \
    scaffolds.fasta \
    --output-dir quast_comparison \
    --threads 2
# This runs QUAST on BOTH assemblies simultaneously for comparison!
📊 Interpreting Your Final Results
Assembly Quality Scorecard
Metric	Tool	Poor	Acceptable	Good	Excellent
N50	QUAST	<10 kb	10-100 kb	100 kb-1 Mb	>1 Mb
BUSCO complete	BUSCO	<50%	50-80%	80-95%	>95%
Contigs placed	RagTag	<50%	50-80%	80-95%	>95%
🚨 Common Errors & Fixes
Error	Likely Cause	Fix
QUAST: No contigs > min length	Assembly is very fragmented	Lower --min-contig to 200
BUSCO: Database not found	First run, downloading	Wait for download; check internet
BUSCO: Very low completeness for virus	Viral genomes not in BUSCO	This is expected; use QUAST genome fraction instead
RagTag: No valid alignments	Query and reference too different	Check you're using the right reference species
RagTag: All contigs unplaced	Reference genome mismatch	Verify reference is the same organism
🎉 Congratulations!
You've completed the full genome assembly pipeline:

Raw Reads (.fastq)
    ↓ FastQC → Fastp → MultiQC
Clean Reads
    ↓ SPAdes / Setu
Draft Assembly
    ↓ QUAST → BUSCO
Assembly Assessment
    ↓ RagTag
Scaffolded Genome Assembly ✅
