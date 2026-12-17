# Day 5 Quiz: Quality Control of Raw Sequencing Data

Test your understanding of SRA downloads, FASTQ/Phred scores, FastQC, `fastp`, and MultiQC.

---

### Q1. How many lines make up one read record in a standard FASTQ file?
- A) 2
- B) 3
- C) 4
- D) 8

<details>
<summary>Show Answer</summary>

**C) 4** — Header (`@`), nucleotide sequence, `+` separator, and ASCII-encoded quality scores.
</details>

### Q2. What does a Phred quality score of Q20 represent?
- A) 90% accuracy (1 in 10 error probability)
- B) 99% accuracy (1 in 100 error probability)
- C) 99.9% accuracy (1 in 1,000 error probability)
- D) 99.99% accuracy (1 in 10,000 error probability)

<details>
<summary>Show Answer</summary>

**B) 99% accuracy (1 in 100 error probability)**.
</details>

### Q3. In Phred+33 ASCII encoding, which quality score corresponds to ASCII 53 (`5`)?
- A) Q10
- B) Q15
- C) Q20
- D) Q30

<details>
<summary>Show Answer</summary>

**C) Q20** — `53 - 33 = 20`.
</details>

### Q4. Which Conda package from Bioconda installs both `prefetch` and `fasterq-dump`?
- A) `multiqc`
- B) `sra-tools`
- C) `fastqc`
- D) `seqtk`

<details>
<summary>Show Answer</summary>

**B) `sra-tools`**.
</details>

### Q5. What happens when you pass a bare run accession (like `SRR37582412`) directly to `fasterq-dump` without running `prefetch` first?
- A) It fails immediately with a missing-file error
- B) It fetches remote SRA data on the fly and extracts FASTQ files
- C) It outputs `.sra` files only without converting to FASTQ
- D) It automatically compresses outputs into `.fastq.gz`

<details>
<summary>Show Answer</summary>

**B) It fetches remote SRA data on the fly and extracts FASTQ files**.
</details>

### Q6. Which `prefetch` flag increases the maximum allowed download file size for large sequencing runs?
- A) `--max-size`
- B) `--split-files`
- C) `--cut_right`
- D) `--nogroup`

<details>
<summary>Show Answer</summary>

**A) `--max-size`** (for example, `--max-size 100G`).
</details>

### Q7. When using WSL on `/mnt/c/...`, why is running heavy `fasterq-dump` I/O or scratch files in a Linux path (like `~/` or `/tmp`) often advantageous?
- A) Windows drives do not support text files
- B) Cross-filesystem I/O to `/mnt/c` can be slower and large temporary files can consume scratch space
- C) `fasterq-dump` cannot write to `/mnt/c`
- D) It converts Phred+64 to Phred+33 automatically

<details>
<summary>Show Answer</summary>

**B) Cross-filesystem I/O to `/mnt/c` can be slower and large temporary files can consume scratch space**.
</details>

### Q8. In FastQC, which module tracks known adapter sequences starting at each read position?
- A) Per Base N Content
- B) Adapter Content
- C) Per Sequence GC Content
- D) Basic Statistics

<details>
<summary>Show Answer</summary>

**B) Adapter Content**.
</details>

### Q9. Why might a *Mycobacterium tuberculosis* (~65% GC) dataset trigger a warning or failure in FastQC's *Per base sequence content* plot even after cleaning?
- A) FastQC tests for equal A/T and G/C frequencies, and high-GC genomes or library priming bias can skew base ratios
- B) FastQC only accepts single-end reads
- C) `fastp` adds random `N` bases to all high-GC reads
- D) High-GC reads always have Phred scores below Q5

<details>
<summary>Show Answer</summary>

**A) FastQC tests for equal A/T and G/C frequencies, and high-GC genomes or library priming bias can skew base ratios**.
</details>

### Q10. In `fastp`, which options trim low-quality bases using a sliding window starting from the 3′ end?
- A) `--trim_front1` and `--trim_front2`
- B) `--cut_right`, `--cut_right_window_size`, and `--cut_right_mean_quality`
- C) `--n_base_limit` and `--length_required`
- D) `--outdir` and `--threads`

<details>
<summary>Show Answer</summary>

**B) `--cut_right`, `--cut_right_window_size`, and `--cut_right_mean_quality`**.
</details>

### Q11. Which `fastp` pair of options trims a fixed number of bases from the 5′ start of Read 1 and Read 2?
- A) `--trim_front1` and `--trim_front2`
- B) `--trim_poly_g` and `--poly_g_min_len`
- C) `--out1` and `--out2`
- D) `--html` and `--json`

<details>
<summary>Show Answer</summary>

**A) `--trim_front1` and `--trim_front2`**.
</details>

### Q12. What does `--length_required 40` do in `fastp`?
- A) Pads all reads shorter than 40 bp with `N`s up to 40 bp
- B) Discards reads shorter than 40 bp after trimming
- C) Sets the sliding window size to 40 bp
- D) Limits the output HTML report to 40 lines

<details>
<summary>Show Answer</summary>

**B) Discards reads shorter than 40 bp after trimming**.
</details>

### Q13. Which `fastp` flag enables automatic adapter detection for paired-end reads?
- A) `--detect_adapter_for_pe`
- B) `--phred64`
- C) `--extract`
- D) `--no-report`

<details>
<summary>Show Answer</summary>

**A) `--detect_adapter_for_pe`**.
</details>

### Q14. What does MultiQC do in a QC pipeline?
- A) Replaces `fastp` for adapter trimming
- B) Aggregates QC outputs from tools like FastQC and `fastp` across samples into a unified report
- C) Downloads raw reads from NCBI SRA
- D) Performs *de novo* genome assembly

<details>
<summary>Show Answer</summary>

**B) Aggregates QC outputs from tools like FastQC and `fastp` across samples into a unified report**.
</details>

### Q15. Which MultiQC flag overwrites an existing report if you re-run MultiQC into the same output location?
- A) `--force` (or `-f`)
- B) `--phred64`
- C) `--memory`
- D) `--delete`

<details>
<summary>Show Answer</summary>

**A) `--force` (or `-f`)**.
</details>
