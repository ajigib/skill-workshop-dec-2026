## Practice exercise

Complete all command-line tasks below using the provided workshop files (`workshop_reads.fastq`, `workshop_seqs.fasta`, and `faulty_script`). Since `seqkit` and `seqtk` are already installed, these exercises practice **`fastp`** in a fresh Conda environment alongside core Unix/Bash commands and `seqkit` on the workshop files.

---

### Exercise Instructions (Command-Line Tasks)

1. **Part C — Conda Environments & Bioconda (`fastp`)**:
   - Check Conda version, channel configuration, and existing environments from the terminal.
   - Create an isolated environment (`fastp_env`), install `fastp` from `bioconda` and `conda-forge`, and verify the installation.
   - Deactivate and remove a temporary test environment cleanly using `conda env remove`.
2. **Part D — Biological File Formats, `seqkit`, and Format Conversion**:
   - Inspect `workshop_reads.fastq` and `workshop_seqs.fasta` with command-line inspection tools (`head`, `wc`, `grep`) to observe FASTQ vs. FASTA record structure.
   - Run statistics analysis on `workshop_reads.fastq` using `seqkit stats`.
   - Convert `simulated_reads1.fq` to FASTA format.
3. **Part E — Bash Scripting, Debugging `faulty_script`, & Pipeline Execution**:
   - Inspect `faulty_script` using `cat` and `less` to locate and fix all shell/Conda/variable bugs in a new script (`fixed_pipeline.sh`).
   - Make `fixed_pipeline.sh` executable (`chmod u+x`), test missing/invalid arguments, and execute it with `workshop_reads.fastq` and a length threshold argument.

---

### Practice Exercise Solutions (`module_1_part_3_Exercises`)

```bash
# [sol-C1] Check Conda version, channel configuration, and existing environments
conda --version
conda config --show channels
conda env list
```

```bash
# [sol-C2] Create fastp_env, install fastp from bioconda and conda-forge, and verify installation
conda create -y -n fastp_env -c bioconda -c conda-forge fastp
conda activate fastp_env
fastp --version
conda list
conda deactivate
```

```bash
# [sol-C3] Create a temporary test environment, verify it, deactivate, and remove it cleanly
conda create -y -n test_env -c bioconda -c conda-forge fastp
conda env list
conda env remove -y -n test_env
conda env list
```

```bash
# [sol-D1] Inspect FASTQ read lines and FASTA headers/line counts to compare record formats
head -n 8 workshop_reads.fastq
grep -c "^@" workshop_reads.fastq
grep "^>" workshop_seqs.fasta
wc -l workshop_seqs.fasta
```

```bash
# [sol-D2] Run basic and detailed sequence statistics on workshop_reads.fastq using seqkit
seqkit stats workshop_reads.fastq
seqkit stats -a workshop_reads.fastq
```

```bash
# [sol-D3] Convert simulated_reads1.fq from FASTQ to FASTA format using seqkit
seqkit fq2fa simulated_reads1.fq > simulated_reads1.fasta
head -n 8 simulated_reads1.fasta
```

```bash
# [sol-E1] Inspect faulty_script before editing using cat and less
cat faulty_script
less faulty_script
```

```bash
# [sol-E2] Write fixed_pipeline.sh with shebang, argument checks, variables, and length filtering
cat << 'EOF' > fixed_pipeline.sh
#!/usr/bin/env bash
set -euo pipefail

# [step-1] Verify that both input FASTQ ($1) and minimum length threshold ($2) are supplied
if [ "$#" -lt 2 ]; then
  echo "Usage: $0 <input_fastq> <min_length>"
  exit 1
fi

# [step-2] Confirm the input file exists before running commands
if [ ! -f "$1" ]; then
  echo "Error: Input file '$1' does not exist."
  exit 1
fi

# [step-3] Assign positional arguments and output filenames to variables
input_fastq="$1"
min_len="$2"
output_fastq="filtered_${min_len}bp.fastq"

# [step-4] Filter reads by minimum length using seqkit and print summary stats
echo "Filtering '$input_fastq' for reads >= ${min_len} bp into '$output_fastq'..."
seqkit seq -m "$min_len" "$input_fastq" > "$output_fastq"
seqkit stats "$input_fastq" "$output_fastq"

# [step-5] Print final output path using the exact variable name
echo "Done! Output saved to '$output_fastq'."
EOF
```

```bash
# [sol-E3] Grant owner execute permission (u+x), test missing arguments, and run with threshold 30
chmod u+x fixed_pipeline.sh
bash fixed_pipeline.sh || true
./fixed_pipeline.sh workshop_reads.fastq 30
head -n 8 filtered_30bp.fastq
```
