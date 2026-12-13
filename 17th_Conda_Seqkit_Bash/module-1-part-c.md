# Day 4: Conda, Sequence Toolkits and bash scripting.
## Skill India 2026 — Hands-on Bioinformatics Training
**Date:** Thursday, 17 December 2026 · **Instructor:** shreya

Module 1, Part C. An introduction to package managers, Conda environments, and installing bioinformatics tools from Bioconda.

Module 1, Part D. A practical guide to biological sequence file formats and manipulating FASTA/FASTQ data using seqkit and seqtk.

Module 1, Part E. A beginner's guide to BASH scripting.

> Every command in this document is run directly in the terminal against the practice dataset supplied in this folder.

## Table of Contents

### Part C
* [What a package manager does](#what-a-package-manager-does)
* [Dependencies](#dependencies)
* [Why package managers are needed](#why-package-managers-are-needed)
* [What is Conda](#what-is-conda)
* [What is a Conda environment](#what-is-a-conda-environment)
* [Environment creation and management](#environment-creation-and-management)
* [Installing from Bioconda](#installing-from-bioconda)
* [Verifying installations](#verifying-installations)

### Part D
* [Different file formats for biological data](#different-file-formats-for-biological-data)
* [Sequence analysis tools: `seqkit` and `seqtk`](#sequence-analysis-tools-seqkit-and-seqtk)

### Part E
* [What a BASH script is](#what-a-bash-script-is)
* [The shebang](#the-shebang)
* [Argument checking](#argument-checking)
* [Variables](#variables)
* [Building and running the pipeline script](#building-and-running-the-pipeline-script)

### Practice
* [Practice exercise](#practice-exercise)

---

## Part C

### What a package manager does
A package manager automatically downloads, installs, updates, configures, and removes software tools and libraries from trusted repositories. Instead of manually searching for source code, compiling binaries, and tracking down missing files, you run a single command and the package manager handles the installation and paths for you.

- Search for available tools and versions
- Install and update software automatically
- Track what is installed and remove packages cleanly

### Dependencies
A dependency is another software tool, library, or specific version of a component that a program needs in order to run properly. For example, a sequence analysis tool or Python script may depend on a specific version of Python, a C/C++ library, or a helper utility already being present on the system.

- **Direct dependency:** A library or tool your program calls directly.
- **Transitive dependency:** A library required by one of your program's dependencies.
- **Version conflict:** When Tool A requires library version `1.x` and Tool B requires version `2.x` on the same system.

### Why package managers are needed
In bioinformatics, tools often have complex dependencies and strict version requirements, and shared servers or laptops usually do not give users administrator (`sudo`) access to install system-wide software. A package manager solves this by resolving compatible package versions automatically and installing tools into user-accessible spaces.

- Avoids manual compilation errors and missing library headaches
- Prevents version conflicts between different pipelines or courses
- Lets students install tools without root/admin privileges
- Makes workflows reproducible across different machines

### What is Conda
Conda is an open-source package and environment manager widely used in bioinformatics and data science. It installs not only Python packages, but also non-Python command-line tools and compiled binaries (such as `seqkit` and `seqtk`) from channels like `bioconda` and `conda-forge`.

### What is a Conda environment
A Conda environment is an isolated directory that holds its own specific set of packages and dependency versions separate from your base system and other environments. This lets you keep different projects or workshops cleanly separated so updating or breaking one environment does not affect another.

---

```bash
# Check that Conda is installed and available in your terminal
conda --version
conda config --show channels
```

```bash
# Create an empty environment named myenv
conda create -n myenv
```

```bash
# Create an environment with a specific Python version and packages
conda create -n myenv python=3.12 numpy pandas
```

```bash
# List all existing Conda environments
conda env list
```

```bash
# Activate myenv
conda activate myenv
```

```bash
# Deactivate the currently active environment
conda deactivate
```

```bash
# Export full environment details (including exact builds and channels) to environment.yml
conda env export > environment.yml
```

```bash
# Export only explicitly requested packages (more portable across operating systems)
conda env export --from-history > environment.yml
```

```bash
# Create a new environment from an environment.yml file
conda env create -f environment.yml
```

```bash
# Rename an environment - Step 1: Deactivate if currently inside the environment
conda deactivate
```

```bash
# Rename an environment - Step 2: Clone the old environment into a new name
conda create --name new_env_name --clone old_env_name
```

```bash
# Rename an environment - Step 3: Remove the old environment once verified
conda env remove --name old_env_name
```

```bash
# Remove an environment completely
conda env remove -n myenv
```

```bash
# Step 1: Create a new Conda environment named seqtk_env with Conda-forge and Bioconda channels
conda create -y -n seqtk_env -c conda-forge -c bioconda
```

```bash
# Step 2: Initialize Conda in the current shell session (needed in some non-interactive or fresh shells)
eval "$(conda shell.bash hook)"
```

```bash
# Step 3: Activate the seqtk_env environment so commands use its isolated packages
conda activate seqtk_env
```

```bash
# Step 4: Install the seqtk tool into the active environment
conda install -y -c bioconda -c conda-forge seqtk
```

```bash
# Verify seqtk works inside the active environment
seqtk --help
```

```bash
# Deactivate the environment when you are finished
conda deactivate
```
## Part D

### Different file formats for biological data

* **FASTA (`.fasta`, `.fa`, `.fna`)**: Plain-text format for nucleotide or amino acid sequences. Each record starts with a `>` header line containing a sequence ID and optional description, followed by sequence lines.
* **FASTQ (`.fastq`, `.fq`)**: Plain-text format for sequencing reads that stores both sequence bases and per-base Phred quality scores (four lines per read: `@` header, sequence, `+` separator, and ASCII-encoded quality string).
* **GFF (`.gff`, `.gff3`)**: Tab-delimited feature annotation format describing genomic features (such as genes, transcripts, and exons) and their coordinates relative to a reference sequence.
* **GTF (`.gtf`)**: Gene Transfer Format, a tab-delimited annotation format closely related to GFF2 and widely used for gene and transcript structure annotations.
* **VCF (`.vcf`)**: Variant Call Format, a structured text format for storing genetic variants (such as SNPs, indels, and structural variants) along with genomic positions, alleles, quality scores, and sample genotypes.

---

### Sequence analysis tools: `seqkit` and `seqtk`

#### `seqkit`

`seqkit` is a fast, cross-platform command-line toolkit for manipulating, filtering, inspecting, and converting FASTA/FASTQ files.

##### 1. Check installed `seqkit` version

```bash
# [seqkit-01] Check the installed version of seqkit
seqkit version
```

##### 2. View `seqkit` help and subcommands

```bash
# [seqkit-02] Display top-level help and available subcommands
seqkit --help
```

##### 3. Basic sequence statistics

```bash
# [seqkit-03] Compute basic summary statistics for workshop_seqs.fasta
seqkit stats workshop_seqs.fasta
```

##### 4. Detailed sequence statistics

```bash
# [seqkit-04] Compute extended summary statistics (-a/--all) including GC content and quartiles
seqkit stats -a workshop_seqs.fasta
```

##### 5. Convert sequence records to tab-delimited format

```bash
# [seqkit-05] Export full header name (-n), sequence ID (-i), and sequence length (-l) as a table
seqkit fx2tab -n -i -l workshop_seqs.fasta
```

##### 6. Remove gaps and filter sequences by length range

```bash
# [seqkit-06] Remove gaps (-g) and retain sequences from 20 (-m 20) to 60 (-M 60) bp in length
seqkit seq -g -m 20 -M 60 workshop_seqs.fasta > length_filtered.fasta
```

##### 7. Select sequences using an ID list

```bash
# [seqkit-07] Extract sequences whose headers/IDs match entries in ids.txt
seqkit grep -f ids.txt workshop_seqs.fasta > selected_by_id.fasta
```

##### 8. Select sequences matching a specific pattern

```bash
# [seqkit-08] Extract sequences matching the pattern "seq_002_geneB"
seqkit grep -p seq_002_geneB workshop_seqs.fasta > geneB.fasta
```

##### 9. Exclude sequences using an ID list

```bash
# [seqkit-09] Invert match (-v) to exclude sequences matching IDs listed in ids.txt
seqkit grep -v -f ids.txt workshop_seqs.fasta > excluded_ids.fasta
```

##### 10. Convert FASTQ reads to FASTA format

```bash
# [seqkit-10] Convert workshop_reads.fastq into FASTA format (reads.fasta)
seqkit fq2fa workshop_reads.fastq > reads.fasta
```

##### 11. Split sequences into fixed-size files

```bash
# [seqkit-11] Split workshop_seqs.fasta into output files containing 2 sequences each (-s 2)
seqkit split -s 2 workshop_seqs.fasta
```

##### 12. Split sequences by sequence ID

```bash
# [seqkit-12] Split workshop_seqs.fasta into separate files grouped by sequence ID (-i)
seqkit split -i workshop_seqs.fasta
```

---

#### `seqtk`

`seqtk` is a lightweight, high-speed C tool for processing FASTA and FASTQ files, well suited for format conversion, subsampling, trimming, and reverse-complement operations in pipelines.

##### 1. Convert FASTQ reads to FASTA format

```bash
# [seqtk-01] Convert workshop_reads.fastq to FASTA format (-a)
seqtk seq -a workshop_reads.fastq > reads.fasta
```

##### 2. Generate reverse-complement sequences

```bash
# [seqtk-02] Output reverse-complement sequences (-r) from workshop_seqs.fasta
seqtk seq -r workshop_seqs.fasta > workshop_seqs.rc.fasta
---

## Part E

### What a BASH script is?

- **Shell**: A command-line interpreter that reads commands typed by the user (or read from a file) and passes them to the operating system kernel to execute. Common shells include `sh`, `bash`, `zsh`, and `fish`.
- **Bash** (Bourne Again Shell): A widely used Unix/Linux shell and command language that extends the original Bourne shell (`sh`) with variables, conditionals, loops, functions, and scripting features.
- **BASH script**: A plain-text file containing a sequence of shell commands and logic that run automatically from top to bottom when executed, making bioinformatics workflows repeatable and easy to share.
- **Why use `.sh`?**: The `.sh` extension is a clear convention indicating a shell script. It helps humans and code editors recognize the file type and apply syntax highlighting, though Linux/macOS executes the file based on its permissions and shebang line rather than the file extension alone.

```bash
# [bash-01] Check which shell you are currently using
echo "$SHELL"
```

```bash
# [run-04] Optional: make seqkit_script.sh executable and run directly
chmod +x seqkit_script.sh && ./seqkit_script.sh workshop_seqs.fasta 50
```

---

### The shebang

The **shebang** (`#!`) is the very first line of a script (`#!/usr/bin/env bash` or `#!/bin/bash`). It tells the operating system kernel which interpreter program should run the rest of the file when executed directly.

```bash
# [shebang-01] Standard portable shebang line placed at line 1 of a Bash script
#!/usr/bin/env bash
```

```bash
# [shebang-02] Direct path shebang to Bash (common on many Linux systems)
#!/bin/bash
```

---

### Argument checking

Argument checking goes inside `seqkit_script.sh` to verify that required inputs (`$1` input file and `$2` minimum sequence length) are supplied and valid before running `seqkit`. In the terminal, test missing or invalid arguments to confirm the script exits cleanly.

- `$#`: Number of arguments passed to the script.
- `$0`: Script name (`seqkit_script.sh`).
- `$1` and `$2`: First (`workshop_seqs.fasta`) and second (`50`) arguments.

```bash
# [args-01] Inside seqkit_script.sh: check input file ($1) and numeric min length ($2)
if [ "$#" -lt 2 ] || [ ! -f "$1" ]; then
  echo "Usage: $0 <input.fasta> <min_length>"
  exit 1
fi

if ! [[ "$2" =~ ^[0-9]+$ ]]; then
  echo "Error: <min_length> must be a positive integer (got '$2')."
  exit 1
fi
```

```bash
# [args-02] Test missing arguments (exits with usage message)
bash seqkit_script.sh
```

```bash
# [args-03] Test missing second argument (exits with usage message)
bash seqkit_script.sh workshop_seqs.fasta
```

```bash
# [args-04] Test non-numeric minimum length argument (exits with error message)
bash seqkit_script.sh workshop_seqs.fasta abc
```

---

### Variables

Variables store values—such as input file paths, length thresholds, and output filenames—so you can reuse them consistently across the script.

- Write assignments with **no spaces** around `=` (e.g., `INPUT_FASTA="$1"`).
- Quote variable expansions (`"$VAR"`) to handle filenames and paths safely.

```bash
# [vars-01] Assign arguments and output path to variables inside seqkit_script.sh
INPUT_FASTA="$1"
MIN_LEN="$2"
OUT_FASTA="filtered_${MIN_LEN}bp.fasta"
```

```bash
# [vars-02] Print variable values to confirm inputs and output target
echo "Input: $INPUT_FASTA | Min length: ${MIN_LEN} bp \vert{} Output:$OUT_FASTA"
```

---

### Building and running the pipeline script

Inspect `seqkit_script.sh` with `cat` or `less`, run it with `workshop_seqs.fasta` and `50`, and review the raw and filtered sequence summaries.

#### Inspecting `seqkit_script.sh` with `cat` and `less`

```bash
# [run-01] Print the full contents of seqkit_script.sh to the terminal
cat seqkit_script.sh
```

```bash
# [run-02] View seqkit_script.sh page by page (press q to quit, / to search)
less seqkit_script.sh
```

#### Running `seqkit_script.sh` and checking output

```bash
# [run-03] Run seqkit_script.sh with workshop_seqs.fasta and minimum length 50
bash seqkit_script.sh workshop_seqs.fasta 50
```

## Practice exercise

Complete the command-line tasks in [`module_1_part_3_Exercises.md`](module_1_part_3_Exercises.md) (includes instructions and solutions).
