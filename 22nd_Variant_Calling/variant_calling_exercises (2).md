<a id="top"></a>

# 🧪 Exercises: SNP and Variant Calling

![Organism](https://img.shields.io/badge/organism-SARS--CoV--2-blue)
![Data](https://img.shields.io/badge/data-shotgun%20Illumina-green)
![Questions](https://img.shields.io/badge/questions-43-orange)
![Download](https://img.shields.io/badge/download-under%205%20MB-lightgrey)

**[📘 Tutorial](variant_calling_tutorial.md)** &nbsp;|&nbsp; **🧪 Exercises** &nbsp;|&nbsp; **[✅ Answers](#answers)**

In the tutorial you ran a pipeline that takes raw Illumina reads and produces a filtered list of single nucleotide polymorphisms (SNPs). Here you run the same pipeline on **new samples** and use the results to answer questions.

> [!TIP]
> Every question has a **💡 Hint**. Try the question on your own first, then click the hint if you are stuck.

> [!NOTE]
> Answers are at the end of this page. Click **✅ Check answer** under a question to jump to its answer, then **↩️ Back to question** to carry on.

## 🗺️ What you will do

```mermaid
flowchart TD
    A["1. Reference and reads"] --> B["2. Align and check"]
    B --> C["3. Call variants"]
    C --> D["4. Filter and extract SNPs"]
    B --> E["5. Find mixed positions"]
    D --> F["6. Build the consensus"]
    D --> G["7. Challenge: swab sample"]
    G --> H["8. Compare samples"]
```

Click a section name to jump to it:

| Section | Questions | Commands |
|---|:---:|---|
| [📖 1. Reference and reads](#section-1) | 5 | Commands given |
| [🧩 2. Alignment](#section-2) | 7 | Commands given |
| [🔎 3. Variant calling](#section-3) | 6 | Commands given |
| [🧹 4. Filtering](#section-4) | 4 | Commands given |
| [🎭 5. Mixed positions](#section-5) | 6 | Commands given |
| [🧬 6. Consensus](#section-6) | 4 | Commands given |
| [🏆 7. Challenge: swab sample](#section-7) | 7 | You write the commands |
| [⚖️ 8. Comparing samples](#section-8) | 4 | You write most commands |

<details>
<summary>☑️ <b>Track your progress</b></summary>

Tick boxes cannot be clicked in a file on GitHub, but they can in an issue. Open a new issue in your own copy of this repository, paste the list below and tick off each section as you finish it.

```markdown
- [ ] Section 1: Reference and reads
- [ ] Section 2: Alignment
- [ ] Section 3: Variant calling
- [ ] Section 4: Filtering
- [ ] Section 5: Mixed positions
- [ ] Section 6: Consensus
- [ ] Section 7: Challenge: swab sample
- [ ] Section 8: Comparing samples
```

</details>

## 🦠 The samples

All the samples come from the same SARS-CoV-2 isolate as the tutorial, USA-WI1/2020. One was sequenced directly from the patient's swab. The others were grown in different cell lines first. All of them are **shotgun** data.

| Sample | Source | Used in |
|---|---|---|
| **SRR11140746** | Grown in Vero E6 cells | Sections 1 to 6 |
| **SRR11140750** | Patient swab, not grown in cells | Sections 7 and 8 |
| **SRR11140748** | Grown in Vero 76 cells | Section 8 |

## 🚀 Getting started

**Step 1.** Activate the environment from the tutorial and check that the tools work:

```bash
conda activate bioset1

bwa 2>&1 | grep Version
samtools --version | head -1
bcftools --version | head -1
```

**Step 2.** Make a folder for this practical and move into it:

```bash
mkdir -p ~/course_data/variant_calling/data
cd ~/course_data/variant_calling/data
```

**Step 3.** Download the reference genome and the reads (less than 5 MB in total):

```bash
# Reference genome
wget https://ftp.ncbi.nlm.nih.gov/genomes/all/GCF/009/858/895/GCF_009858895.2_ASM985889v3/GCF_009858895.2_ASM985889v3_genomic.fna.gz
gunzip -c GCF_009858895.2_ASM985889v3_genomic.fna.gz > ref.fa

# Reads
URL=https://raw.githubusercontent.com/nf-core/test-datasets/0352d53e2f93f46b4d38a057231db9700f0e9d12/illumina/sispa
for s in SRR11140746 SRR11140748 SRR11140750; do
  wget $URL/${s}_R1.fastq.gz
  wget $URL/${s}_R2.fastq.gz
done

ls -lh
```

You should see `ref.fa`, the original `.fna.gz` file and six `.fastq.gz` files.

> [!IMPORTANT]
> Run every command from this `data` folder. If you open a new terminal, activate the environment and `cd` into the folder again.

<details>
<summary>🆘 <b>Something not working?</b></summary>

| Problem | What to try |
|---|---|
| `command not found` | Run `conda activate bioset1` |
| `No such file or directory` | Run `pwd` and `ls` to check that you are in the `data` folder |
| `wget` is not installed | Use `curl -O` followed by the same address |
| `zcat` fails on macOS | Use `gzcat` instead |
| A command stops with an index error | Run the matching index command again: `samtools index` for BAM files, `bcftools index -f` for VCF files |

</details>

---

<a id="section-1"></a>

## 📖 1. Looking at the reference and the reads

Index the reference genome:

```bash
bwa index ref.fa
samtools faidx ref.fa
```

Look at the index made by samtools. The first column is the sequence name and the second is its length:

```bash
cat ref.fa.fai
```

Look at the first read. Each read takes up **four lines** in a FASTQ file: name, sequence, a `+` line, and base qualities.

```bash
zcat SRR11140746_R1.fastq.gz | head -4
```

Check the read quality with FastQC:

```bash
mkdir -p qc
fastqc --extract --outdir qc SRR11140746_R1.fastq.gz SRR11140746_R2.fastq.gz
cut -f1,2 qc/SRR11140746_R1_fastqc/summary.txt
```

<details>
<summary>📁 <b>Checkpoint:</b> files you should have now</summary>

- `ref.fa.bwt`
- `ref.fa.fai`
- `qc/SRR11140746_R1_fastqc.html`

</details>

### ✏️ Questions

<a id="q1-1"></a>

**Q1.1** &nbsp; What is the name of the reference sequence, and how long is it?

<details>
<summary>💡 <b>Hint</b></summary>

Look at the first two columns of `ref.fa.fai`.

</details>

[✅ Check answer](#a1-1)


<a id="q1-2"></a>

**Q1.2** &nbsp; How many read pairs are in sample SRR11140746?

<details>
<summary>💡 <b>Hint</b></summary>

Count the lines in the R1 file with `zcat` and `wc -l`, then divide by 4.

</details>

[✅ Check answer](#a1-2)


<a id="q1-3"></a>

**Q1.3** &nbsp; How many bases were sequenced in total, and how long is the longest read?

<details>
<summary>💡 <b>Hint</b></summary>

This command prints the number of reads, total bases and longest read for R1. Run it for R2 as well.

```bash
zcat SRR11140746_R1.fastq.gz \
  | awk 'NR%4==2 {n++; s+=length($0); if (length($0)>m) m=length($0)} END {print n, s, m}'
```

</details>

[✅ Check answer](#a1-3)


<a id="q1-4"></a>

**Q1.4** &nbsp; What average depth do you expect?

<details>
<summary>💡 <b>Hint</b></summary>

Total bases in R1 and R2, divided by the genome length.

</details>

[✅ Check answer](#a1-4)


<a id="q1-5"></a>

**Q1.5** &nbsp; In the FastQC summary for R1, which module fails? Do the reads need adapter trimming?

<details>
<summary>💡 <b>Hint</b></summary>

Look for the word `FAIL` in the first column. Then find the line called *Adapter Content*.

</details>

[✅ Check answer](#a1-5)


### 🎯 Quick quiz

Why do we index the reference genome?

Click the option you think is right:

<details>
<summary>A. To correct errors in it</summary>

❌ <b>Not quite.</b> Indexing never changes the sequence.

</details>

<details>
<summary>B. To let tools find positions quickly</summary>

✅ <b>Correct.</b> It works like the index of a book.

</details>

<details>
<summary>C. To make the file smaller</summary>

❌ <b>Not quite.</b> Indexing adds extra files. It does not shrink the reference.

</details>

<p align="right"><a href="#top">⬆️ Back to top</a></p>

---

<a id="section-2"></a>

## 🧩 2. Aligning the reads and checking the alignment

Run steps 3 to 7 of the tutorial on the new sample:

```bash
# Align
bwa mem -t 4 -R '@RG\tID:SRR11140746\tSM:SRR11140746\tPL:illumina' \
  ref.fa SRR11140746_R1.fastq.gz SRR11140746_R2.fastq.gz > SRR11140746.sam

# Convert to BAM and sort by read name
samtools view -b SRR11140746.sam > SRR11140746.bam
samtools sort -n -o SRR11140746.querysort.bam SRR11140746.bam

# Fix mate information
samtools fixmate -m SRR11140746.querysort.bam SRR11140746.fixmate.bam

# Sort by position
samtools sort -o SRR11140746.positionsort.bam SRR11140746.fixmate.bam

# Mark duplicates and index
samtools markdup SRR11140746.positionsort.bam SRR11140746.markdup.bam
samtools index SRR11140746.markdup.bam
```

Now check the alignment:

```bash
samtools flagstat SRR11140746.markdup.bam
samtools coverage SRR11140746.markdup.bam
```

<details>
<summary>📁 <b>Checkpoint:</b> files you should have now</summary>

- `SRR11140746.markdup.bam`
- `SRR11140746.markdup.bam.bai`

</details>

### ✏️ Questions

<a id="q2-1"></a>

**Q2.1** &nbsp; How many **primary** reads are in the BAM file? How does this relate to the number of read pairs?

<details>
<summary>💡 <b>Hint</b></summary>

Find the `flagstat` line that ends in `primary`. Compare it with your answer to Q1.2.

</details>

[✅ Check answer](#a2-1)


<a id="q2-2"></a>

**Q2.2** &nbsp; The first line of `flagstat` ("in total") shows a larger number. Which type of read explains the difference?

<details>
<summary>💡 <b>Hint</b></summary>

Work out the difference between the two numbers. Then look for a `flagstat` line with that count.

</details>

[✅ Check answer](#a2-2)


<a id="q2-3"></a>

**Q2.3** &nbsp; What percentage of primary reads are properly paired?

<details>
<summary>💡 <b>Hint</b></summary>

Find the `properly paired` line in the `flagstat` output.

</details>

[✅ Check answer](#a2-3)


<a id="q2-4"></a>

**Q2.4** &nbsp; How many reads were marked as duplicates? What percentage of the primary reads is that?

<details>
<summary>💡 <b>Hint</b></summary>

Find the `primary duplicates` line, then divide it by the number of primary reads.

</details>

[✅ Check answer](#a2-4)


<a id="q2-5"></a>

**Q2.5** &nbsp; What are the mean depth and the percentage of the genome covered? Is the mean depth close to the value you predicted in section 1?

<details>
<summary>💡 <b>Hint</b></summary>

In the `samtools coverage` output, look at the columns `meandepth` and `coverage`.

</details>

[✅ Check answer](#a2-5)


<a id="q2-6"></a>

**Q2.6** &nbsp; How many positions have a depth below 10? What percentage of the genome is that?

<details>
<summary>💡 <b>Hint</b></summary>

`samtools depth -a` prints one line per position, with the depth in column 3.

```bash
samtools depth -a SRR11140746.markdup.bam | awk '$3<10' | wc -l
```

</details>

[✅ Check answer](#a2-6)


<a id="q2-7"></a>

**Q2.7** &nbsp; Why do we sort by read name first and then sort again by position?

<details>
<summary>💡 <b>Hint</b></summary>

Look at steps 5 and 7 of the tutorial. In what order does each tool need the reads?

</details>

[✅ Check answer](#a2-7)


### 🎯 Quick quiz

What does `samtools markdup` do to duplicate reads by default?

Click the option you think is right:

<details>
<summary>A. Deletes them</summary>

❌ <b>Not quite.</b> The reads stay in the BAM file.

</details>

<details>
<summary>B. Flags them</summary>

✅ <b>Correct.</b> The variant caller then skips the flagged reads.

</details>

<details>
<summary>C. Merges them into one read</summary>

❌ <b>Not quite.</b> Each read keeps its own line in the BAM file.

</details>

<p align="right"><a href="#top">⬆️ Back to top</a></p>

---

<a id="section-3"></a>

## 🔎 3. Calling variants and reading a VCF file

Call variants as in step 8 of the tutorial:

```bash
bcftools mpileup -d 10000 -Ou -f ref.fa SRR11140746.markdup.bam \
  | bcftools call --ploidy 1 -mv -Oz -o SRR11140746.vcf.gz

bcftools index SRR11140746.vcf.gz
```

Look at the variants, first as full VCF lines and then with only the main fields:

```bash
bcftools view -H SRR11140746.vcf.gz

bcftools query -H -f '%POS\t%REF\t%ALT\t%QUAL\t%INFO/DP\t%INFO/DP4\t[%GT]\n' SRR11140746.vcf.gz
```

<details>
<summary>📁 <b>Checkpoint:</b> files you should have now</summary>

- `SRR11140746.vcf.gz`
- `SRR11140746.vcf.gz.csi`

</details>

### ✏️ Questions

<a id="q3-1"></a>

**Q3.1** &nbsp; How many variants were called in total? How many are SNPs and how many are indels?

<details>
<summary>💡 <b>Hint</b></summary>

`bcftools view -H -v snps` and `-v indels`, with `wc -l`.

</details>

[✅ Check answer](#a3-1)


<a id="q3-2"></a>

**Q3.2** &nbsp; What do the INFO tags **DP** and **DP4** mean?

<details>
<summary>💡 <b>Hint</b></summary>

Use `bcftools view -h` and `grep` to find their descriptions in the header.

</details>

[✅ Check answer](#a3-2)


<a id="q3-3"></a>

**Q3.3** &nbsp; Describe the variant at position **17373**: the reference base, alternate base, quality and depth. How many high-quality reads support the reference base, and how many support the alternate base?

<details>
<summary>💡 <b>Hint</b></summary>

The columns are POS, REF, ALT, QUAL, DP, DP4 and GT. DP4 lists ref-forward, ref-reverse, alt-forward and alt-reverse reads.

</details>

[✅ Check answer](#a3-3)


<a id="q3-4"></a>

**Q3.4** &nbsp; What type of variant is at position **20297**? How many bases are gained or lost? Would you expect it to shift the reading frame?

<details>
<summary>💡 <b>Hint</b></summary>

Compare the lengths of REF and ALT. Then remember how many bases make up one codon.

</details>

[✅ Check answer](#a3-4)


<a id="q3-5"></a>

**Q3.5** &nbsp; Position 17373 is the last base of a codon that covers positions 17371 to 17373. Does the SNP change the amino acid?

<details>
<summary>💡 <b>Hint</b></summary>

The command below prints the reference codon. Look up both codons in a genetic code table.

```bash
samtools faidx ref.fa NC_045512.2:17371-17373
```

</details>

[✅ Check answer](#a3-5)


<a id="q3-6"></a>

**Q3.6** &nbsp; We used `--ploidy 1`. Why is this correct for a virus, and what is the default?

<details>
<summary>💡 <b>Hint</b></summary>

How many copies of its genome does one virus particle carry? The flag table in step 8 of the tutorial also helps.

</details>

[✅ Check answer](#a3-6)


### 🎯 Quick quiz

Which VCF field tells you how confident the caller is that a variant is real?

Click the option you think is right:

<details>
<summary>A. DP</summary>

❌ <b>Not quite.</b> DP is the number of reads that cover the position.

</details>

<details>
<summary>B. QUAL</summary>

✅ <b>Correct.</b> A higher value means more confidence.

</details>

<details>
<summary>C. GT</summary>

❌ <b>Not quite.</b> GT is the genotype.

</details>

<p align="right"><a href="#top">⬆️ Back to top</a></p>

---

<a id="section-4"></a>

## 🧹 4. Filtering variants and extracting SNPs

Filter the variants, then keep only the SNPs (steps 9 and 10 of the tutorial):

```bash
bcftools filter -e 'QUAL<30 || DP<10' SRR11140746.vcf.gz -Oz -o SRR11140746.filtered.vcf.gz
bcftools index SRR11140746.filtered.vcf.gz

bcftools view -v snps SRR11140746.filtered.vcf.gz -Oz -o SRR11140746.snps.vcf.gz
bcftools index SRR11140746.snps.vcf.gz
```

<details>
<summary>📁 <b>Checkpoint:</b> files you should have now</summary>

- `SRR11140746.filtered.vcf.gz`
- `SRR11140746.snps.vcf.gz`

</details>

### ✏️ Questions

<a id="q4-1"></a>

**Q4.1** &nbsp; How many variants are in the filtered file, and how many are in the SNP file?

<details>
<summary>💡 <b>Hint</b></summary>

Count the lines without the header: `bcftools view -H FILE | wc -l`

</details>

[✅ Check answer](#a4-1)


<a id="q4-2"></a>

**Q4.2** &nbsp; Which variant is in the filtered file but not in the SNP file? Was it a poor-quality call?

<details>
<summary>💡 <b>Hint</b></summary>

Print both files with the `bcftools query` command from section 3. Then look at QUAL and DP for the variant that is missing.

</details>

[✅ Check answer](#a4-2)


<a id="q4-3"></a>

**Q4.3** &nbsp; A QUAL of 30 means a 1 in 1000 chance that the call is wrong. What does a QUAL of 20 mean?

<details>
<summary>💡 <b>Hint</b></summary>

Error probability = 10^(-QUAL/10).

</details>

[✅ Check answer](#a4-3)


<a id="q4-4"></a>

**Q4.4** &nbsp; A variant has QUAL = 45 and DP = 8. Does it pass the filter `-e 'QUAL<30 || DP<10'`? What would happen if you used `&&` (and) instead of `||` (or)?

<details>
<summary>💡 <b>Hint</b></summary>

Test each half of the condition on its own first. Then combine them with *or*, and after that with *and*.

</details>

[✅ Check answer](#a4-4)


### 🎯 Quick quiz

In `bcftools filter -e`, what does `-e` mean?

Click the option you think is right:

<details>
<summary>A. Keep variants that match the condition</summary>

❌ <b>Not quite.</b> That is <code>-i</code> (include).

</details>

<details>
<summary>B. Remove variants that match the condition</summary>

✅ <b>Correct.</b> The <code>e</code> stands for <b>exclude</b>.

</details>

<details>
<summary>C. Edit variants that match the condition</summary>

❌ <b>Not quite.</b> Filtering does not edit the bases.

</details>

<p align="right"><a href="#top">⬆️ Back to top</a></p>

---

<a id="section-5"></a>

## 🎭 5. Finding mixed positions

With `--ploidy 1` the caller chooses one base at each position. Call the variants again with the default ploidy to look for mixtures (step 12 of the tutorial), and keep only the SNPs:

```bash
bcftools mpileup -d 10000 -Ou -f ref.fa SRR11140746.markdup.bam \
  | bcftools call -mv \
  | bcftools view -v snps -Oz -o SRR11140746.mixed.vcf.gz

bcftools query -f '%POS\t%REF\t%ALT\t%QUAL\t%INFO/DP\t%INFO/DP4\t[%GT]\n' SRR11140746.mixed.vcf.gz
```

<details>
<summary>📁 <b>Checkpoint:</b> files you should have now</summary>

- `SRR11140746.mixed.vcf.gz`

</details>

### ✏️ Questions

<a id="q5-1"></a>

**Q5.1** &nbsp; How many SNPs are listed now? How many of them pass the filter QUAL ≥ 30 and DP ≥ 10?

<details>
<summary>💡 <b>Hint</b></summary>

Go through the rows one at a time and check the QUAL and DP columns.

</details>

[✅ Check answer](#a5-1)


<a id="q5-2"></a>

**Q5.2** &nbsp; For each SNP that fails, say whether it fails on QUAL, on DP, or on both.

<details>
<summary>💡 <b>Hint</b></summary>

Compare each value with the cut-offs. Read the `<` sign carefully.

</details>

[✅ Check answer](#a5-2)


<a id="q5-3"></a>

**Q5.3** &nbsp; Use DP4 to calculate the alternate allele fraction at position **11335**.

<details>
<summary>💡 <b>Hint</b></summary>

DP4 is ref-forward, ref-reverse, alt-forward, alt-reverse.

</details>

[✅ Check answer](#a5-3)


<a id="q5-4"></a>

**Q5.4** &nbsp; The genotype at 11335 is `0/1`, which means heterozygous in a human. What could it mean in a virus?

<details>
<summary>💡 <b>Hint</b></summary>

One virus particle has one genome copy. How many virus particles are in a sample?

</details>

[✅ Check answer](#a5-4)


<a id="q5-5"></a>

**Q5.5** &nbsp; Why was 11335 not reported in section 3?

<details>
<summary>💡 <b>Hint</b></summary>

Compare the `bcftools call` commands in sections 3 and 5. Which option is different?

</details>

[✅ Check answer](#a5-5)


<a id="q5-6"></a>

**Q5.6** &nbsp; A **transition** is A↔G or C↔T. Any other change is a **transversion**. How many of each are in this SNP list? Check your answer with `bcftools stats SRR11140746.mixed.vcf.gz | grep TSTV`.

<details>
<summary>💡 <b>Hint</b></summary>

Write down the REF and ALT base for each SNP. Then sort the pairs into the two groups.

</details>

[✅ Check answer](#a5-6)


### 🎯 Quick quiz

An example position has `DP4=40,40,10,10`. What is the alternate allele fraction?

Click the option you think is right:

<details>
<summary>A. 0.25</summary>

❌ <b>Not quite.</b> This divides alternate by reference (20 / 80). Divide by <b>all</b> reads instead.

</details>

<details>
<summary>B. 0.20</summary>

✅ <b>Correct.</b> Alternate reads = 20, all reads = 100, so 20 / 100 = 0.20.

</details>

<details>
<summary>C. 0.10</summary>

❌ <b>Not quite.</b> Count the alternate reads on <b>both</b> strands.

</details>

<p align="right"><a href="#top">⬆️ Back to top</a></p>

---

<a id="section-6"></a>

## 🧬 6. Building a consensus sequence

Build the genome sequence of this sample (step 11 of the tutorial):

```bash
samtools depth -a -J SRR11140746.markdup.bam \
  | awk '$3<10 {print $1"\t"$2-1"\t"$2}' > SRR11140746.lowdepth.bed

bcftools consensus -f ref.fa -m SRR11140746.lowdepth.bed \
  SRR11140746.filtered.vcf.gz > SRR11140746.consensus.fa
```

Print its length and the number of unknown bases (`N`):

```bash
grep -v '>' SRR11140746.consensus.fa | tr -d '\n' | wc -c
grep -v '>' SRR11140746.consensus.fa | tr -cd 'N' | wc -c
```

<details>
<summary>📁 <b>Checkpoint:</b> files you should have now</summary>

- `SRR11140746.lowdepth.bed`
- `SRR11140746.consensus.fa`

</details>

### ✏️ Questions

<a id="q6-1"></a>

**Q6.1** &nbsp; How long is the consensus? Why is it not the same length as the reference?

<details>
<summary>💡 <b>Hint</b></summary>

Which of your filtered variants changes the length of the sequence?

</details>

[✅ Check answer](#a6-1)


<a id="q6-2"></a>

**Q6.2** &nbsp; How many `N` bases does it contain, and what do they mean?

<details>
<summary>💡 <b>Hint</b></summary>

Look at the condition in the `awk` command that made the `.bed` file.

</details>

[✅ Check answer](#a6-2)


<a id="q6-3"></a>

**Q6.3** &nbsp; What would go wrong if we did not mask low-depth positions?

<details>
<summary>💡 <b>Hint</b></summary>

Which base would be written at a position that has no reads?

</details>

[✅ Check answer](#a6-3)


<a id="q6-4"></a>

**Q6.4** &nbsp; Why do we use the filtered file here, and not the SNP-only file?

<details>
<summary>💡 <b>Hint</b></summary>

Think about your answer to Q4.2.

</details>

[✅ Check answer](#a6-4)


### 🎯 Quick quiz

Which file do lineage tools such as Pangolin need?

Click the option you think is right:

<details>
<summary>A. The BAM file</summary>

❌ <b>Not quite.</b> That holds the aligned reads.

</details>

<details>
<summary>B. The list of low-depth positions</summary>

❌ <b>Not quite.</b> That is only used to mask the consensus.

</details>

<details>
<summary>C. The consensus FASTA</summary>

✅ <b>Correct.</b> It is the genome sequence of your sample.

</details>

<p align="right"><a href="#top">⬆️ Back to top</a></p>

---

<a id="section-7"></a>

## 🏆 7. Challenge: the swab sample

Now run the pipeline on **SRR11140750** without being given the commands. This sample was sequenced directly from the patient's swab, so it contains far less virus.

Use the same steps and settings as in sections 2 to 4, and finish with `SRR11140750.vcf.gz`, `SRR11140750.filtered.vcf.gz` and `SRR11140750.snps.vcf.gz`.

<details>
<summary>💡 <b>Hint</b></summary>

Copy your earlier commands and replace `SRR11140746` with `SRR11140750` everywhere, including the read group.

</details>

<details>
<summary>📁 <b>Checkpoint:</b> files you should have now</summary>

- `SRR11140750.markdup.bam`
- `SRR11140750.vcf.gz`
- `SRR11140750.filtered.vcf.gz`
- `SRR11140750.snps.vcf.gz`

</details>

### ✏️ Questions

<a id="q7-1"></a>

**Q7.1** &nbsp; How many read pairs does this sample have? What are the mean depth and the percentage of the genome covered?

<details>
<summary>💡 <b>Hint</b></summary>

Use the same commands as in Q1.2 and Q2.5.

</details>

[✅ Check answer](#a7-1)


<a id="q7-2"></a>

**Q7.2** &nbsp; How many variants are in the **unfiltered** file? How many are SNPs?

<details>
<summary>💡 <b>Hint</b></summary>

Use the same commands as in Q3.1.

</details>

[✅ Check answer](#a7-2)


<a id="q7-3"></a>

**Q7.3** &nbsp; How many variants remain after filtering?

<details>
<summary>💡 <b>Hint</b></summary>

Use the same command as in Q7.2, but on the filtered file.

</details>

[✅ Check answer](#a7-3)


<a id="q7-4"></a>

**Q7.4** &nbsp; How many of the unfiltered SNPs have QUAL ≥ 30? What does this tell you about using QUAL alone as a filter?

<details>
<summary>💡 <b>Hint</b></summary>

Use `-i` to include variants: `bcftools view -H -v snps -i 'QUAL>=30' FILE | wc -l`. Then look at DP4 for those SNPs.

</details>

[✅ Check answer](#a7-4)


<a id="q7-5"></a>

**Q7.5** &nbsp; Look at position 17373 in the unfiltered file. How many reads cover it, and what do they show? Do you think this SNP is real?

<details>
<summary>💡 <b>Hint</b></summary>

Print the DP and DP4 values with `bcftools query`. Then compare with what you found at this position in section 3.

</details>

[✅ Check answer](#a7-5)


<a id="q7-6"></a>

**Q7.6** &nbsp; A classmate says: "The filtered file is empty, so the swab virus is identical to the reference." Are they right?

<details>
<summary>💡 <b>Hint</b></summary>

What does a variant need in order to pass the filter? Does this sample have enough reads for that?

</details>

[✅ Check answer](#a7-6)


<a id="q7-7"></a>

**Q7.7** &nbsp; In section 6, every position with a depth below 10 became `N`. Count these positions for this sample. What percentage of the genome would be `N`? Would you use such a consensus to assign a lineage?

<details>
<summary>💡 <b>Hint</b></summary>

Use the `samtools depth -a -J` command from section 6 and count the lines. Then divide by the genome length.

</details>

[✅ Check answer](#a7-7)


### 🎯 Quick quiz

Sample A has 5x depth and sample B has 100x. Whose variant calls do you trust more?

Click the option you think is right:

<details>
<summary>A. Sample A</summary>

❌ <b>Not quite.</b> With about 5 reads, one error can look like a variant.

</details>

<details>
<summary>B. Sample B</summary>

✅ <b>Correct.</b> With about 100 reads, a single error stands out as an error.

</details>

<details>
<summary>C. Both equally</summary>

❌ <b>Not quite.</b> Depth has a large effect on confidence.

</details>

<p align="right"><a href="#top">⬆️ Back to top</a></p>

---

<a id="section-8"></a>

## ⚖️ 8. Comparing samples

Run the pipeline on **SRR11140748** up to `SRR11140748.filtered.vcf.gz`. Then compare its filtered variants with those of SRR11140746:

```bash
bcftools isec -p compare SRR11140746.filtered.vcf.gz SRR11140748.filtered.vcf.gz
cat compare/README.txt
```

<details>
<summary>📁 <b>Checkpoint:</b> files you should have now</summary>

- `SRR11140748.filtered.vcf.gz`
- `compare/README.txt`

</details>

### ✏️ Questions

<a id="q8-1"></a>

**Q8.1** &nbsp; How many variants are shared, and how many are found in only one sample?

<details>
<summary>💡 <b>Hint</b></summary>

`compare/README.txt` explains what each output file contains.

</details>

[✅ Check answer](#a8-1)


<a id="q8-2"></a>

**Q8.2** &nbsp; Now compare the filtered variants of SRR11140746 with the **unfiltered** variants of the swab, SRR11140750. Are the variants from the cell-grown virus also seen in the swab?

<details>
<summary>💡 <b>Hint</b></summary>

Use `bcftools isec` again with a new output folder, and give it `SRR11140750.vcf.gz` as the second file.

</details>

[✅ Check answer](#a8-2)


<a id="q8-3"></a>

**Q8.3** &nbsp; Look for a mixture at position 11335 in SRR11140748, using the method from section 5. What is the alternate allele fraction? How does it compare with SRR11140746?

<details>
<summary>💡 <b>Hint</b></summary>

Use the commands from section 5 with the new sample name. Then calculate the fraction from DP4, as in Q5.3.

</details>

[✅ Check answer](#a8-3)


<a id="q8-4"></a>

**Q8.4** &nbsp; Do the swab reads show the alternate base at 11335? Can you conclude that the mixture was absent from the patient?

<details>
<summary>💡 <b>Hint</b></summary>

The command below prints the read counts for each base.

```bash
bcftools mpileup -a AD -d 10000 -Ou -f ref.fa -r NC_045512.2:11335 SRR11140750.markdup.bam \
  | bcftools query -f '%POS\t%REF\t%ALT\tDP=%INFO/DP\tAD=[%AD]\n'
```

</details>

[✅ Check answer](#a8-4)


### 🎯 Quick quiz

What does `bcftools isec` do?

Click the option you think is right:

<details>
<summary>A. Compares VCF files and splits the variants into shared and private</summary>

✅ <b>Correct.</b> Each group is written to its own file.

</details>

<details>
<summary>B. Joins two VCF files into one</summary>

❌ <b>Not quite.</b> That is the job of <code>bcftools merge</code> or <code>bcftools concat</code>.

</details>

<details>
<summary>C. Removes low-quality variants</summary>

❌ <b>Not quite.</b> That is the job of <code>bcftools filter</code>.

</details>

<p align="right"><a href="#top">⬆️ Back to top</a></p>

---

## 🎉 Well done!

You have reached the end of the practical. The answers are below.

**[📘 Back to the tutorial](variant_calling_tutorial.md)**

---

<a id="answers"></a>

## ✅ Answers

> [!TIP]
> Every answer is hidden. Click **Show answer** to open one at a time, so you do not see the others by accident.

[Section 1](#answers-1) &nbsp;·&nbsp; [Section 2](#answers-2) &nbsp;·&nbsp; [Section 3](#answers-3) &nbsp;·&nbsp; [Section 4](#answers-4) &nbsp;·&nbsp; [Section 5](#answers-5) &nbsp;·&nbsp; [Section 6](#answers-6) &nbsp;·&nbsp; [Section 7](#answers-7) &nbsp;·&nbsp; [Section 8](#answers-8)

<details>
<summary>📊 <b>All key numbers in one table</b> (spoilers!)</summary>

| Check | SRR11140746 (Vero E6) | SRR11140748 (Vero 76) | SRR11140750 (swab) |
|---|---|---|---|
| Read pairs | 7,196 | 8,447 | 369 |
| Primary reads marked as duplicates | 132 (0.9%) | 178 (1.1%) | 2 (0.3%) |
| Mean depth | 105.5 | 125.6 | 5.0 |
| Genome covered | 99.67% | 99.79% | 80.15% |
| Variants called (`--ploidy 1`) | 2 | 2 | 9 |
| SNPs / indels | 1 / 1 | 1 / 1 | 8 / 1 |
| Variants after filtering | 2 | 2 | 0 |
| Filtered positions | 17373, 20297 | 17373, 20297 | none |
| Alternate fraction at 11335 | 0.20 | 0.18 | 0 (only 2 reads) |

</details>

<details>
<summary>🔧 <b>How these answers were checked</b></summary>

Every output block below was produced by running the command above it, with bwa 0.7.19, samtools 1.25, bcftools 1.25 and FastQC 0.13.0.

The read counts, positions, depths and genotypes were also checked with bwa 0.7.17, samtools 1.17 and bcftools 1.17, and with 1, 2, 4 and 8 threads. They were identical. QUAL values can differ slightly between versions.

</details>

<a id="answers-1"></a>

### 📖 1. Looking at the reference and the reads

<details>
<summary>💻 <b>Show the commands for this section</b></summary>

```bash
bwa index ref.fa
samtools faidx ref.fa
```

</details>

<a id="a1-1"></a>

**Q1.1** &nbsp; What is the name of the reference sequence, and how long is it?

<details>
<summary>👉 <b>Show answer</b></summary>

```bash
cut -f1,2 ref.fa.fai
```

Output:

```text
NC_045512.2	29903
```

The sequence is **NC_045512.2** and it is **29,903** bases long.

</details>

[↩️ Back to question](#q1-1)


<a id="a1-2"></a>

**Q1.2** &nbsp; How many read pairs are in sample SRR11140746?

<details>
<summary>👉 <b>Show answer</b></summary>

```bash
echo $(( $(zcat SRR11140746_R1.fastq.gz | wc -l) / 4 ))
```

Output:

```text
7196
```

**7,196 read pairs.** R2 has the same number of reads, because each read in R1 has a partner in R2.

</details>

[↩️ Back to question](#q1-2)


<a id="a1-3"></a>

**Q1.3** &nbsp; How many bases were sequenced in total, and how long is the longest read?

<details>
<summary>👉 <b>Show answer</b></summary>

```bash
for r in 1 2; do
  zcat SRR11140746_R$r.fastq.gz \
    | awk 'NR%4==2 {n++; s+=length($0); if (length($0)>m) m=length($0)} END {print n, s, m}'
done
```

Output:

```text
7196 1609884 251
7196 1594703 251
```

Total bases = 1,609,884 + 1,594,703 = **3,204,587**. The longest read is **251** bases.

</details>

[↩️ Back to question](#q1-3)


<a id="a1-4"></a>

**Q1.4** &nbsp; What average depth do you expect?

<details>
<summary>👉 <b>Show answer</b></summary>

3,204,587 / 29,903 = **about 107x**.

</details>

[↩️ Back to question](#q1-4)


<a id="a1-5"></a>

**Q1.5** &nbsp; In the FastQC summary for R1, which module fails? Do the reads need adapter trimming?

<details>
<summary>👉 <b>Show answer</b></summary>

```bash
mkdir -p qc
fastqc --extract --outdir qc SRR11140746_R1.fastq.gz SRR11140746_R2.fastq.gz
```

```bash
cut -f1,2 qc/SRR11140746_R1_fastqc/summary.txt
```

Output:

```text
PASS	Basic Statistics
PASS	Per base sequence quality
PASS	Per tile sequence quality
PASS	Per sequence quality scores
FAIL	Per base sequence content
WARN	Per sequence GC content
PASS	Per base N content
WARN	Sequence Length Distribution
PASS	Sequence Duplication Levels
WARN	Overrepresented sequences
PASS	Adapter Content
```

**Per base sequence content** fails. This is common in randomly primed libraries, because the primers leave a bias at the start of the reads. **Adapter Content** passes, so **no adapter trimming is needed**.

</details>

[↩️ Back to question](#q1-5)


<p align="right"><a href="#top">⬆️ Back to top</a></p>


<a id="answers-2"></a>

### 🧩 2. Aligning the reads and checking the alignment

<details>
<summary>💻 <b>Show the commands for this section</b></summary>

```bash
bwa mem -t 4 -R '@RG\tID:SRR11140746\tSM:SRR11140746\tPL:illumina' \
  ref.fa SRR11140746_R1.fastq.gz SRR11140746_R2.fastq.gz > SRR11140746.sam
samtools view -b SRR11140746.sam > SRR11140746.bam
samtools sort -n -o SRR11140746.querysort.bam SRR11140746.bam
samtools fixmate -m SRR11140746.querysort.bam SRR11140746.fixmate.bam
samtools sort -o SRR11140746.positionsort.bam SRR11140746.fixmate.bam
samtools markdup SRR11140746.positionsort.bam SRR11140746.markdup.bam
samtools index SRR11140746.markdup.bam
```

```bash
samtools flagstat SRR11140746.markdup.bam
```

Output:

```text
14824 + 0 in total (QC-passed reads + QC-failed reads)
14392 + 0 primary
0 + 0 secondary
432 + 0 supplementary
132 + 0 duplicates
132 + 0 primary duplicates
14824 + 0 mapped (100.00% : N/A)
14392 + 0 primary mapped (100.00% : N/A)
14392 + 0 paired in sequencing
7196 + 0 read1
7196 + 0 read2
14234 + 0 properly paired (98.90% : N/A)
14392 + 0 with itself and mate mapped
0 + 0 singletons (0.00% : N/A)
0 + 0 with mate mapped to a different chr
0 + 0 with mate mapped to a different chr (mapQ>=5)
```

</details>

<a id="a2-1"></a>

**Q2.1** &nbsp; How many **primary** reads are in the BAM file? How does this relate to the number of read pairs?

<details>
<summary>👉 <b>Show answer</b></summary>

**14,392**, which is 2 × 7,196: one R1 read and one R2 read for every pair. No reads were lost.

</details>

[↩️ Back to question](#q2-1)


<a id="a2-2"></a>

**Q2.2** &nbsp; The first line of `flagstat` ("in total") shows a larger number. Which type of read explains the difference?

<details>
<summary>👉 <b>Show answer</b></summary>

**Supplementary** alignments. There are 432 of them: 14,392 + 432 = 14,824. They appear when one read is split and its parts align to different places, so the read gets more than one line in the BAM file.

</details>

[↩️ Back to question](#q2-2)


<a id="a2-3"></a>

**Q2.3** &nbsp; What percentage of primary reads are properly paired?

<details>
<summary>👉 <b>Show answer</b></summary>

**98.90%** (14,234 reads).

</details>

[↩️ Back to question](#q2-3)


<a id="a2-4"></a>

**Q2.4** &nbsp; How many reads were marked as duplicates? What percentage of the primary reads is that?

<details>
<summary>👉 <b>Show answer</b></summary>

**132**, which is 132 / 14,392 = **0.9%**. A low value is expected for shotgun data, because the fragments start at random positions.

</details>

[↩️ Back to question](#q2-4)


<a id="a2-5"></a>

**Q2.5** &nbsp; What are the mean depth and the percentage of the genome covered? Is the mean depth close to the value you predicted in section 1?

<details>
<summary>👉 <b>Show answer</b></summary>

```bash
samtools coverage SRR11140746.markdup.bam
```

Output:

```text
#rname	startpos	endpos	numreads	covbases	coverage	meandepth	meanbaseq	meanmapq
NC_045512.2	1	29903	14692	29803	99.6656	105.53	38.3	60
```

The mean depth is **105.5x** and **99.67%** of the genome is covered. The depth is close to the predicted 107x. It is slightly lower because duplicates are not counted and the unaligned ends of some reads are clipped.

</details>

[↩️ Back to question](#q2-5)


<a id="a2-6"></a>

**Q2.6** &nbsp; How many positions have a depth below 10? What percentage of the genome is that?

<details>
<summary>👉 <b>Show answer</b></summary>

```bash
samtools depth -a SRR11140746.markdup.bam | awk '$3<10' | wc -l
```

Output:

```text
519
```

**519 positions**, which is 519 / 29,903 = **1.7%** of the genome.

</details>

[↩️ Back to question](#q2-6)


<a id="a2-7"></a>

**Q2.7** &nbsp; Why do we sort by read name first and then sort again by position?

<details>
<summary>👉 <b>Show answer</b></summary>

`samtools fixmate` needs the two reads of a pair next to each other, so the file must be sorted by **name**. `samtools markdup`, `samtools index` and `bcftools mpileup` need reads in genome order, so the file must then be sorted by **position**.

</details>

[↩️ Back to question](#q2-7)


<p align="right"><a href="#top">⬆️ Back to top</a></p>


<a id="answers-3"></a>

### 🔎 3. Calling variants and reading a VCF file

<details>
<summary>💻 <b>Show the commands for this section</b></summary>

```bash
bcftools mpileup -d 10000 -Ou -f ref.fa SRR11140746.markdup.bam \
  | bcftools call --ploidy 1 -mv -Oz -o SRR11140746.vcf.gz
bcftools index SRR11140746.vcf.gz
```

```bash
bcftools query -H -f '%POS\t%REF\t%ALT\t%QUAL\t%INFO/DP\t%INFO/DP4\t[%GT]\n' SRR11140746.vcf.gz
```

Output:

```text
#[1]POS	[2]REF	[3]ALT	[4]QUAL	[5]DP	[6]DP4	[7]SRR11140746:GT
17373	C	T	225.417	118	0,0,35,37	1
20297	AATTA	AA	228.404	39	0,3,14,20	1
```

</details>

<a id="a3-1"></a>

**Q3.1** &nbsp; How many variants were called in total? How many are SNPs and how many are indels?

<details>
<summary>👉 <b>Show answer</b></summary>

```bash
bcftools view -H SRR11140746.vcf.gz | wc -l
bcftools view -H -v snps SRR11140746.vcf.gz | wc -l
bcftools view -H -v indels SRR11140746.vcf.gz | wc -l
```

Output:

```text
2
1
1
```

**2 variants: 1 SNP and 1 indel.**

</details>

[↩️ Back to question](#q3-1)


<a id="a3-2"></a>

**Q3.2** &nbsp; What do the INFO tags **DP** and **DP4** mean?

<details>
<summary>👉 <b>Show answer</b></summary>

```bash
bcftools view -h SRR11140746.vcf.gz | grep -E 'ID=(DP|DP4),'
```

Output:

```text
##INFO=<ID=DP,Number=1,Type=Integer,Description="Raw read depth">
##INFO=<ID=DP4,Number=4,Type=Integer,Description="Number of high-quality ref-forward , ref-reverse, alt-forward and alt-reverse bases">
```

**DP** is the raw number of reads covering the position, whichever base they show. **DP4** splits the high-quality bases into four counts: reference forward, reference reverse, alternate forward, alternate reverse.

</details>

[↩️ Back to question](#q3-2)


<a id="a3-3"></a>

**Q3.3** &nbsp; Describe the variant at position **17373**: the reference base, alternate base, quality and depth. How many high-quality reads support the reference base, and how many support the alternate base?

<details>
<summary>👉 <b>Show answer</b></summary>

A SNP, **C→T**, with QUAL **225** and depth **118**. DP4 is `0,0,35,37`, so **0** high-quality reads support the reference and 35 + 37 = **72** support the alternate base, on both strands. This is a very convincing SNP.

</details>

[↩️ Back to question](#q3-3)


<a id="a3-4"></a>

**Q3.4** &nbsp; What type of variant is at position **20297**? How many bases are gained or lost? Would you expect it to shift the reading frame?

<details>
<summary>👉 <b>Show answer</b></summary>

A **deletion**: `AATTA` becomes `AA`, so **3 bases are lost**. A codon is three bases long, so the reading frame should **not** shift.

</details>

[↩️ Back to question](#q3-4)


<a id="a3-5"></a>

**Q3.5** &nbsp; Position 17373 is the last base of a codon that covers positions 17371 to 17373. Does the SNP change the amino acid?

<details>
<summary>👉 <b>Show answer</b></summary>

```bash
samtools faidx ref.fa NC_045512.2:17371-17373
```

Output:

```text
>NC_045512.2:17371-17373
GCC
```

The reference codon is `GCC` and the new codon is `GCT`. Both code for **alanine**, so the amino acid does **not** change. This is a **synonymous** SNP.

</details>

[↩️ Back to question](#q3-5)


<a id="a3-6"></a>

**Q3.6** &nbsp; We used `--ploidy 1`. Why is this correct for a virus, and what is the default?

<details>
<summary>👉 <b>Show answer</b></summary>

A virus particle carries **one** copy of its genome, so each position has one allele. The default in `bcftools call` is **2** copies, which suits humans.

</details>

[↩️ Back to question](#q3-6)


<p align="right"><a href="#top">⬆️ Back to top</a></p>


<a id="answers-4"></a>

### 🧹 4. Filtering variants and extracting SNPs

<details>
<summary>💻 <b>Show the commands for this section</b></summary>

```bash
bcftools filter -e 'QUAL<30 || DP<10' SRR11140746.vcf.gz -Oz -o SRR11140746.filtered.vcf.gz
bcftools index SRR11140746.filtered.vcf.gz
bcftools view -v snps SRR11140746.filtered.vcf.gz -Oz -o SRR11140746.snps.vcf.gz
bcftools index SRR11140746.snps.vcf.gz
```

</details>

<a id="a4-1"></a>

**Q4.1** &nbsp; How many variants are in the filtered file, and how many are in the SNP file?

<details>
<summary>👉 <b>Show answer</b></summary>

```bash
bcftools view -H SRR11140746.filtered.vcf.gz | wc -l
bcftools view -H SRR11140746.snps.vcf.gz | wc -l
```

Output:

```text
2
1
```

**2** in the filtered file and **1** in the SNP file.

</details>

[↩️ Back to question](#q4-1)


<a id="a4-2"></a>

**Q4.2** &nbsp; Which variant is in the filtered file but not in the SNP file? Was it a poor-quality call?

<details>
<summary>👉 <b>Show answer</b></summary>

The **deletion at 20297**. It was a **high-quality** call (QUAL 228, depth 39). It is missing only because we kept SNPs alone. A SNP file is therefore not a complete list of differences from the reference.

</details>

[↩️ Back to question](#q4-2)


<a id="a4-3"></a>

**Q4.3** &nbsp; A QUAL of 30 means a 1 in 1000 chance that the call is wrong. What does a QUAL of 20 mean?

<details>
<summary>👉 <b>Show answer</b></summary>

10^(-20/10) = 0.01, so a **1 in 100** chance that the call is wrong (99% confidence).

</details>

[↩️ Back to question](#q4-3)


<a id="a4-4"></a>

**Q4.4** &nbsp; A variant has QUAL = 45 and DP = 8. Does it pass the filter `-e 'QUAL<30 || DP<10'`? What would happen if you used `&&` (and) instead of `||` (or)?

<details>
<summary>👉 <b>Show answer</b></summary>

**No.** With `||` (or), a variant is removed if **either** condition is true, and DP is below 10. With `&&` (and), it would be removed only if **both** were true, so this variant would be **kept**.

</details>

[↩️ Back to question](#q4-4)


<p align="right"><a href="#top">⬆️ Back to top</a></p>


<a id="answers-5"></a>

### 🎭 5. Finding mixed positions

<details>
<summary>💻 <b>Show the commands for this section</b></summary>

```bash
bcftools mpileup -d 10000 -Ou -f ref.fa SRR11140746.markdup.bam \
  | bcftools call -mv \
  | bcftools view -v snps -Oz -o SRR11140746.mixed.vcf.gz
```

```bash
bcftools query -f '%POS\t%REF\t%ALT\t%QUAL\t%INFO/DP\t%INFO/DP4\t[%GT]\n' SRR11140746.mixed.vcf.gz
```

Output:

```text
137	T	A	5.90816	8	6,0,1,0	0/1
6018	A	G	5.53412	10	4,2,1,0	0/1
7401	C	T	9.86421	16	5,4,1,1	0/1
11335	G	T	220.177	185	39,60,14,10	0/1
17373	C	T	225.417	118	0,0,35,37	1/1
```

</details>

<a id="a5-1"></a>

**Q5.1** &nbsp; How many SNPs are listed now? How many of them pass the filter QUAL ≥ 30 and DP ≥ 10?

<details>
<summary>👉 <b>Show answer</b></summary>

```bash
bcftools view -H SRR11140746.mixed.vcf.gz | wc -l
bcftools view -H -e 'QUAL<30 || DP<10' SRR11140746.mixed.vcf.gz | wc -l
```

Output:

```text
5
2
```

**5 SNPs** are listed and **2** pass: 11335 and 17373.

</details>

[↩️ Back to question](#q5-1)


<a id="a5-2"></a>

**Q5.2** &nbsp; For each SNP that fails, say whether it fails on QUAL, on DP, or on both.

<details>
<summary>👉 <b>Show answer</b></summary>

| Position | QUAL below 30? | DP below 10? | Reason |
|---|---|---|---|
| 137 | Yes | Yes (8) | Both |
| 6018 | Yes | No (10) | QUAL only |
| 7401 | Yes | No (16) | QUAL only |

Position 6018 has a depth of exactly 10. It does not fail on depth, because the filter removes values **below** 10.

</details>

[↩️ Back to question](#q5-2)


<a id="a5-3"></a>

**Q5.3** &nbsp; Use DP4 to calculate the alternate allele fraction at position **11335**.

<details>
<summary>👉 <b>Show answer</b></summary>

DP4 is `39,60,14,10`. Reference = 39 + 60 = 99. Alternate = 14 + 10 = 24. Fraction = 24 / (99 + 24) = 24 / 123 = **0.20 (20%)**.

</details>

[↩️ Back to question](#q5-3)


<a id="a5-4"></a>

**Q5.4** &nbsp; The genotype at 11335 is `0/1`, which means heterozygous in a human. What could it mean in a virus?

<details>
<summary>👉 <b>Show answer</b></summary>

It suggests a **mixture**: about one in five virus genomes in the sample carries T, and the rest carry G. A mixture can also come from contamination or a systematic error, so it needs checking. Here the alternate reads are on both strands (14 and 10), which argues against a simple sequencing error.

</details>

[↩️ Back to question](#q5-4)


<a id="a5-5"></a>

**Q5.5** &nbsp; Why was 11335 not reported in section 3?

<details>
<summary>👉 <b>Show answer</b></summary>

With `--ploidy 1`, the caller must choose **one** base. Most reads (80%) carry the reference base, so it chose the reference and reported no variant.

</details>

[↩️ Back to question](#q5-5)


<a id="a5-6"></a>

**Q5.6** &nbsp; A **transition** is A↔G or C↔T. Any other change is a **transversion**. How many of each are in this SNP list? Check your answer with `bcftools stats SRR11140746.mixed.vcf.gz | grep TSTV`.

<details>
<summary>👉 <b>Show answer</b></summary>

```bash
bcftools stats SRR11140746.mixed.vcf.gz | grep TSTV
```

Output:

```text
# TSTV, transitions/transversions
# TSTV	[2]id	[3]ts	[4]tv	[5]ts/tv	[6]ts (1st ALT)	[7]tv (1st ALT)	[8]ts/tv (1st ALT)
TSTV	0	3	2	1.50	3	2	1.50
```

**3 transitions** (6018 A→G, 7401 C→T, 17373 C→T) and **2 transversions** (137 T→A, 11335 G→T). Ts/Tv = 1.5. With only five SNPs this ratio is not meaningful. It becomes useful with hundreds or thousands.

</details>

[↩️ Back to question](#q5-6)


<p align="right"><a href="#top">⬆️ Back to top</a></p>


<a id="answers-6"></a>

### 🧬 6. Building a consensus sequence

<details>
<summary>💻 <b>Show the commands for this section</b></summary>

```bash
samtools depth -a -J SRR11140746.markdup.bam \
  | awk '$3<10 {print $1"\t"$2-1"\t"$2}' > SRR11140746.lowdepth.bed
bcftools consensus -f ref.fa -m SRR11140746.lowdepth.bed \
  SRR11140746.filtered.vcf.gz > SRR11140746.consensus.fa
```

</details>

<a id="a6-1"></a>

**Q6.1** &nbsp; How long is the consensus? Why is it not the same length as the reference?

<details>
<summary>👉 <b>Show answer</b></summary>

```bash
grep -v '>' SRR11140746.consensus.fa | tr -d '\n' | wc -c
```

Output:

```text
29900
```

**29,900** bases: 3 fewer than the reference, because of the 3-base deletion at 20297.

</details>

[↩️ Back to question](#q6-1)


<a id="a6-2"></a>

**Q6.2** &nbsp; How many `N` bases does it contain, and what do they mean?

<details>
<summary>👉 <b>Show answer</b></summary>

```bash
grep -v '>' SRR11140746.consensus.fa | tr -cd 'N' | wc -c
```

Output:

```text
516
```

**516.** `N` means "unknown": fewer than 10 reads cover these positions.

This is 3 fewer than the 519 found in section 2. The `-J` option counts reads that span a deletion, so the three deleted bases are no longer treated as low depth.

</details>

[↩️ Back to question](#q6-2)


<a id="a6-3"></a>

**Q6.3** &nbsp; What would go wrong if we did not mask low-depth positions?

<details>
<summary>👉 <b>Show answer</b></summary>

Positions with little or no data would be filled with the **reference** base. The consensus would then claim that the sample matches the reference there, although we do not know.

</details>

[↩️ Back to question](#q6-3)


<a id="a6-4"></a>

**Q6.4** &nbsp; Why do we use the filtered file here, and not the SNP-only file?

<details>
<summary>👉 <b>Show answer</b></summary>

The SNP-only file has lost the **deletion**. The consensus would then contain three bases that the virus does not have.

</details>

[↩️ Back to question](#q6-4)


<p align="right"><a href="#top">⬆️ Back to top</a></p>


<a id="answers-7"></a>

### 🏆 7. Challenge: the swab sample

<details>
<summary>💻 <b>Show the commands for this section</b></summary>

```bash
bwa mem -t 4 -R '@RG\tID:SRR11140750\tSM:SRR11140750\tPL:illumina' \
  ref.fa SRR11140750_R1.fastq.gz SRR11140750_R2.fastq.gz > SRR11140750.sam
samtools view -b SRR11140750.sam > SRR11140750.bam
samtools sort -n -o SRR11140750.querysort.bam SRR11140750.bam
samtools fixmate -m SRR11140750.querysort.bam SRR11140750.fixmate.bam
samtools sort -o SRR11140750.positionsort.bam SRR11140750.fixmate.bam
samtools markdup SRR11140750.positionsort.bam SRR11140750.markdup.bam
samtools index SRR11140750.markdup.bam

bcftools mpileup -d 10000 -Ou -f ref.fa SRR11140750.markdup.bam \
  | bcftools call --ploidy 1 -mv -Oz -o SRR11140750.vcf.gz
bcftools index SRR11140750.vcf.gz
bcftools filter -e 'QUAL<30 || DP<10' SRR11140750.vcf.gz -Oz -o SRR11140750.filtered.vcf.gz
bcftools index SRR11140750.filtered.vcf.gz
bcftools view -v snps SRR11140750.filtered.vcf.gz -Oz -o SRR11140750.snps.vcf.gz
bcftools index SRR11140750.snps.vcf.gz
```

</details>

<a id="a7-1"></a>

**Q7.1** &nbsp; How many read pairs does this sample have? What are the mean depth and the percentage of the genome covered?

<details>
<summary>👉 <b>Show answer</b></summary>

```bash
echo $(( $(zcat SRR11140750_R1.fastq.gz | wc -l) / 4 ))
samtools coverage SRR11140750.markdup.bam
```

Output:

```text
369
#rname	startpos	endpos	numreads	covbases	coverage	meandepth	meanbaseq	meanmapq
NC_045512.2	1	29903	787	23968	80.1525	5.0195	38.3	60
```

**369 read pairs**, a mean depth of only **5.0x**, and **80.15%** of the genome covered.

</details>

[↩️ Back to question](#q7-1)


<a id="a7-2"></a>

**Q7.2** &nbsp; How many variants are in the **unfiltered** file? How many are SNPs?

<details>
<summary>👉 <b>Show answer</b></summary>

```bash
bcftools view -H SRR11140750.vcf.gz | wc -l
bcftools view -H -v snps SRR11140750.vcf.gz | wc -l
bcftools query -f '%POS\t%REF\t%ALT\t%QUAL\t%INFO/DP\t%INFO/DP4\n' SRR11140750.vcf.gz
```

Output:

```text
9
8
179	T	C	30.4183	2	0,0,0,1
3618	T	C	30.4183	2	0,0,0,1
9303	C	T	30.4183	2	0,0,0,1
17373	C	T	90.4151	4	0,0,1,1
18973	G	A	9.88514	1	0,0,0,1
20297	AATTA	AA	47.4146	2	0,0,1,1
20920	T	C	9.88514	1	0,0,1,0
22937	T	C	30.4183	2	0,0,1,0
25481	G	A	30.4183	2	0,0,1,0
```

**9 variants, of which 8 are SNPs.** This is more than in the deeper sample, although it is the same virus isolate. With so few reads, a single sequencing error can look like a variant.

</details>

[↩️ Back to question](#q7-2)


<a id="a7-3"></a>

**Q7.3** &nbsp; How many variants remain after filtering?

<details>
<summary>👉 <b>Show answer</b></summary>

```bash
bcftools view -H SRR11140750.filtered.vcf.gz | wc -l
```

Output:

```text
0
```

**None.** Every variant has a depth below 10.

</details>

[↩️ Back to question](#q7-3)


<a id="a7-4"></a>

**Q7.4** &nbsp; How many of the unfiltered SNPs have QUAL ≥ 30? What does this tell you about using QUAL alone as a filter?

<details>
<summary>👉 <b>Show answer</b></summary>

```bash
bcftools view -H -v snps -i 'QUAL>=30' SRR11140750.vcf.gz | wc -l
```

Output:

```text
6
```

**6 of the 8** (179, 3618, 9303, 17373, 22937 and 25481). Five of these six rest on **one** high-quality read. QUAL alone is not enough, which is why we also filter on depth.

</details>

[↩️ Back to question](#q7-4)


<a id="a7-5"></a>

**Q7.5** &nbsp; Look at position 17373 in the unfiltered file. How many reads cover it, and what do they show? Do you think this SNP is real?

<details>
<summary>👉 <b>Show answer</b></summary>

Four reads cover it, and both high-quality reads show **T** (DP4 `0,0,1,1`). On its own this is weak evidence. However, the same SNP is very well supported in the cell-grown samples of this isolate, so it is **very probably real**. The filter removed a true SNP because the depth was too low.

</details>

[↩️ Back to question](#q7-5)


<a id="a7-6"></a>

**Q7.6** &nbsp; A classmate says: "The filtered file is empty, so the swab virus is identical to the reference." Are they right?

<details>
<summary>👉 <b>Show answer</b></summary>

**No, we cannot say that.** An empty file means that no variant had enough evidence. It does not mean that there are no differences. Position 17373 is a good example.

</details>

[↩️ Back to question](#q7-6)


<a id="a7-7"></a>

**Q7.7** &nbsp; In section 6, every position with a depth below 10 became `N`. Count these positions for this sample. What percentage of the genome would be `N`? Would you use such a consensus to assign a lineage?

<details>
<summary>👉 <b>Show answer</b></summary>

```bash
samtools depth -a -J SRR11140750.markdup.bam | awk '$3<10' | wc -l
```

Output:

```text
25252
```

25,252 / 29,903 = **84%**. This is **far too incomplete** for a reliable lineage. The sample needs more sequencing.

</details>

[↩️ Back to question](#q7-7)


<p align="right"><a href="#top">⬆️ Back to top</a></p>


<a id="answers-8"></a>

### ⚖️ 8. Comparing samples

<details>
<summary>💻 <b>Show the commands for this section</b></summary>

```bash
bwa mem -t 4 -R '@RG\tID:SRR11140748\tSM:SRR11140748\tPL:illumina' \
  ref.fa SRR11140748_R1.fastq.gz SRR11140748_R2.fastq.gz > SRR11140748.sam
samtools view -b SRR11140748.sam > SRR11140748.bam
samtools sort -n -o SRR11140748.querysort.bam SRR11140748.bam
samtools fixmate -m SRR11140748.querysort.bam SRR11140748.fixmate.bam
samtools sort -o SRR11140748.positionsort.bam SRR11140748.fixmate.bam
samtools markdup SRR11140748.positionsort.bam SRR11140748.markdup.bam
samtools index SRR11140748.markdup.bam

bcftools mpileup -d 10000 -Ou -f ref.fa SRR11140748.markdup.bam \
  | bcftools call --ploidy 1 -mv -Oz -o SRR11140748.vcf.gz
bcftools filter -e 'QUAL<30 || DP<10' SRR11140748.vcf.gz -Oz -o SRR11140748.filtered.vcf.gz
bcftools index SRR11140748.filtered.vcf.gz
```

</details>

<a id="a8-1"></a>

**Q8.1** &nbsp; How many variants are shared, and how many are found in only one sample?

<details>
<summary>👉 <b>Show answer</b></summary>

```bash
bcftools isec -p compare SRR11140746.filtered.vcf.gz SRR11140748.filtered.vcf.gz
for f in 0000 0001 0002; do echo "$f: $(bcftools view -H compare/$f.vcf | wc -l)"; done
bcftools query -f '%POS\t%REF\t%ALT\n' compare/0002.vcf
```

Output:

```text
0000: 0
0001: 0
0002: 2
17373	C	T
20297	AATTA	AA
```

`0000.vcf` holds variants found only in the first file, `0001.vcf` those found only in the second, and `0002.vcf` those found in both. **Both variants (17373 and 20297) are shared, and none are unique to one sample.**

</details>

[↩️ Back to question](#q8-1)


<a id="a8-2"></a>

**Q8.2** &nbsp; Now compare the filtered variants of SRR11140746 with the **unfiltered** variants of the swab, SRR11140750. Are the variants from the cell-grown virus also seen in the swab?

<details>
<summary>👉 <b>Show answer</b></summary>

```bash
bcftools isec -p compare_swab SRR11140746.filtered.vcf.gz SRR11140750.vcf.gz
for f in 0000 0001 0002; do echo "$f: $(bcftools view -H compare_swab/$f.vcf | wc -l)"; done
bcftools query -f '%POS\t%REF\t%ALT\n' compare_swab/0002.vcf
```

Output:

```text
0000: 0
0001: 7
0002: 2
17373	C	T
20297	AATTA	AA
```

**Yes, both.** This suggests that they were already present in the patient and did not appear while the virus was growing in cells. The other 7 swab variants are not in the cell-grown sample and are probably errors.

</details>

[↩️ Back to question](#q8-2)


<a id="a8-3"></a>

**Q8.3** &nbsp; Look for a mixture at position 11335 in SRR11140748, using the method from section 5. What is the alternate allele fraction? How does it compare with SRR11140746?

<details>
<summary>👉 <b>Show answer</b></summary>

```bash
bcftools mpileup -d 10000 -Ou -f ref.fa SRR11140748.markdup.bam \
  | bcftools call -mv \
  | bcftools view -v snps -e 'QUAL<30 || DP<10' \
  | bcftools query -f '%POS\t%REF\t%ALT\t%INFO/DP4\t[%GT]\n' \
  | awk '{split($4,d,","); print $0"\t"(d[3]+d[4])/(d[1]+d[2]+d[3]+d[4])}'
```

Output:

```text
11335	G	T	57,55,8,16	0/1	0.176471
17373	C	T	0,0,58,54	1/1	1
```

**Yes.** DP4 is `57,55,8,16`, so the fraction is 24 / 136 = **0.18 (18%)**, close to the 0.20 in SRR11140746. Finding it in more than one sample makes a random error unlikely. It is not proof, because a systematic error could repeat in libraries made in the same way.

</details>

[↩️ Back to question](#q8-3)


<a id="a8-4"></a>

**Q8.4** &nbsp; Do the swab reads show the alternate base at 11335? Can you conclude that the mixture was absent from the patient?

<details>
<summary>👉 <b>Show answer</b></summary>

```bash
bcftools mpileup -a AD -d 10000 -Ou -f ref.fa -r NC_045512.2:11335 SRR11140750.markdup.bam \
  | bcftools query -f '%POS\t%REF\t%ALT\tDP=%INFO/DP\tAD=[%AD]\n'
```

Output:

```text
11335	G	<*>	DP=3	AD=2,0
```

No. AD (the read count for each base) shows **2** reads with the reference base and none with T. The `<*>` symbol means "any other base" and has 0 reads.

We **cannot** conclude that the mixture was absent from the patient. If 20% of the viruses carried T, two reads would both show G 64% of the time (0.8 × 0.8). Many more reads would be needed to answer this question.

</details>

[↩️ Back to question](#q8-4)


<p align="right"><a href="#top">⬆️ Back to top</a></p>
