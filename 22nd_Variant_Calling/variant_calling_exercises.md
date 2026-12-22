<a id="top"></a>

# 🧪 Exercises: SNP and Variant Calling

![Organism](https://img.shields.io/badge/organism-SARS--CoV--2-blue)
![Data](https://img.shields.io/badge/data-shotgun%20Illumina-green)
![Questions](https://img.shields.io/badge/questions-43-orange)
![Hints](https://img.shields.io/badge/command%20hints-43-purple)
![Download](https://img.shields.io/badge/download-under%205%20MB-lightgrey)

**[📘 Tutorial](variant_calling_tutorial.md)** &nbsp;|&nbsp; **🧪 Exercises**

In the tutorial you ran a pipeline that takes raw Illumina reads and produces a filtered list of single nucleotide polymorphisms (SNPs). Here you run the same pipeline on **new samples** and use the results to answer questions.

> [!TIP]
> Try each question on your own first. If you are stuck, open the hints in this order:
>
> 1. **💡 Hint** tells you what to look for.
> 2. **💻 Command hint** gives you the command with blanks. Replace each `____` with the right file name, option or number, then run it.

> [!NOTE]
> Write down your answers and the commands you used as you go.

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

**Q1.1** &nbsp; What is the name of the reference sequence, and how long is it?

<details>
<summary>💡 <b>Hint</b></summary>

Look at the first two columns of `ref.fa.fai`.

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
cut -f1,2 ____
```

</details>

<br>

**Q1.2** &nbsp; How many read pairs are in sample SRR11140746?

<details>
<summary>💡 <b>Hint</b></summary>

Count the lines in the R1 file with `zcat` and `wc -l`, then divide by 4.

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
zcat ____ | wc -l
```

Divide the result by 4.

</details>

<br>

**Q1.3** &nbsp; How many bases were sequenced in total, and how long is the longest read?

<details>
<summary>💡 <b>Hint</b></summary>

Each read takes four lines in a FASTQ file, and the second line is the sequence. Count the letters on those lines.

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
zcat ____ \
  | awk 'NR%4==2 {n++; s+=length($0); if (length($0)>m) m=length($0)} END {print n, s, m}'
```

The columns printed are: reads, total bases, longest read. Run it once for R1 and once for R2.

</details>

<br>

**Q1.4** &nbsp; What average depth do you expect?

<details>
<summary>💡 <b>Hint</b></summary>

Total bases in R1 and R2, divided by the genome length.

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
awk 'BEGIN {print (____ + ____) / ____}'
```

Fill in: bases in R1, bases in R2, genome length.

</details>

<br>

**Q1.5** &nbsp; In the FastQC summary for R1, which module fails? Do the reads need adapter trimming?

<details>
<summary>💡 <b>Hint</b></summary>

Look for the word `FAIL` in the first column. Then find the line called *Adapter Content*.

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
grep -E '____|Adapter' qc/SRR11140746_R1_fastqc/summary.txt
```

Fill in the word that FastQC uses for a failed module.

</details>

<br>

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

**Q2.1** &nbsp; How many **primary** reads are in the BAM file? How does this relate to the number of read pairs?

<details>
<summary>💡 <b>Hint</b></summary>

Find the `flagstat` line that ends in `primary`. Compare it with your answer to Q1.2.

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
samtools flagstat SRR11140746.markdup.bam | grep '____$'
```

</details>

<br>

**Q2.2** &nbsp; The first line of `flagstat` ("in total") shows a larger number. Which type of read explains the difference?

<details>
<summary>💡 <b>Hint</b></summary>

Work out the difference between the two numbers. Then look for a `flagstat` line with that count.

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
samtools flagstat SRR11140746.markdup.bam | head -n ____
```

Print enough lines to see the total, primary, secondary and supplementary counts.

</details>

<br>

**Q2.3** &nbsp; What percentage of primary reads are properly paired?

<details>
<summary>💡 <b>Hint</b></summary>

Find the `properly paired` line in the `flagstat` output.

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
samtools flagstat ____ | grep 'properly ____'
```

</details>

<br>

**Q2.4** &nbsp; How many reads were marked as duplicates? What percentage of the primary reads is that?

<details>
<summary>💡 <b>Hint</b></summary>

Find the `primary duplicates` line, then divide it by the number of primary reads.

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
samtools flagstat ____ | grep 'primary ____'

awk 'BEGIN {print 100 * ____ / ____}'
```

The second command works out the percentage: duplicates, then primary reads.

</details>

<br>

**Q2.5** &nbsp; What are the mean depth and the percentage of the genome covered? Is the mean depth close to the value you predicted in section 1?

<details>
<summary>💡 <b>Hint</b></summary>

In the `samtools coverage` output, look at the columns `meandepth` and `coverage`.

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
samtools coverage SRR11140746.markdup.bam | cut -f____,____
```

Fill in the numbers of the two columns you need. Count the columns in the header line.

</details>

<br>

**Q2.6** &nbsp; How many positions have a depth below 10? What percentage of the genome is that?

<details>
<summary>💡 <b>Hint</b></summary>

`samtools depth -a` prints one line for every position: sequence name, position and depth.

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
samtools depth -a SRR11140746.markdup.bam | awk '$____<____' | wc -l
```

Fill in the column number that holds the depth, and the cut-off.

</details>

<br>

**Q2.7** &nbsp; Why do we sort by read name first and then sort again by position?

<details>
<summary>💡 <b>Hint</b></summary>

Look at steps 5 and 7 of the tutorial. In what order does each tool need the reads?

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
samtools view -H ____ | grep '^@HD'
```

Run this on the `querysort` file and then on the `markdup` file. `SO:` shows the sort order.

</details>

<br>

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

**Q3.1** &nbsp; How many variants were called in total? How many are SNPs and how many are indels?

<details>
<summary>💡 <b>Hint</b></summary>

`bcftools view -H -v snps` and `-v indels`, with `wc -l`.

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
bcftools view -H ____ | wc -l

bcftools view -H -v ____ SRR11140746.vcf.gz | wc -l
```

Run the second command twice, once for each type of variant.

</details>

<br>

**Q3.2** &nbsp; What do the INFO tags **DP** and **DP4** mean?

<details>
<summary>💡 <b>Hint</b></summary>

Use `bcftools view -h` and `grep` to find their descriptions in the header.

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
bcftools view -h ____ | grep -E 'ID=(____|____),'
```

</details>

<br>

**Q3.3** &nbsp; Describe the variant at position **17373**: the reference base, alternate base, quality and depth. How many high-quality reads support the reference base, and how many support the alternate base?

<details>
<summary>💡 <b>Hint</b></summary>

The columns are POS, REF, ALT, QUAL, DP, DP4 and GT. DP4 lists ref-forward, ref-reverse, alt-forward and alt-reverse reads.

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
bcftools query -i 'POS=____' -f '%POS\t%REF\t%ALT\t%QUAL\t%INFO/DP\t%INFO/DP4\n' SRR11140746.vcf.gz
```

</details>

<br>

**Q3.4** &nbsp; What type of variant is at position **20297**? How many bases are gained or lost? Would you expect it to shift the reading frame?

<details>
<summary>💡 <b>Hint</b></summary>

Compare the lengths of REF and ALT. Then remember how many bases make up one codon.

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
bcftools query -i 'POS=____' -f '%REF\t%ALT\n' SRR11140746.vcf.gz
```

</details>

<br>

**Q3.5** &nbsp; Position 17373 is the last base of a codon that covers positions 17371 to 17373. Does the SNP change the amino acid?

<details>
<summary>💡 <b>Hint</b></summary>

Print the reference codon and change its last base to the SNP. Then look up both codons in a genetic code table.

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
samtools faidx ref.fa NC_045512.2:____-____
```

Fill in the first and last position of the codon.

</details>

<br>

**Q3.6** &nbsp; We used `--ploidy 1`. Why is this correct for a virus, and what is the default?

<details>
<summary>💡 <b>Hint</b></summary>

How many copies of its genome does one virus particle carry? The flag table in step 8 of the tutorial also helps.

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
bcftools mpileup -Ou -f ref.fa -r NC_045512.2:17373 ____ \
  | bcftools call -mv -Ou -o /dev/null
```

This calls one position **without** setting the ploidy. Read the note that `bcftools call` prints on the screen.

</details>

<br>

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

**Q4.1** &nbsp; How many variants are in the filtered file, and how many are in the SNP file?

<details>
<summary>💡 <b>Hint</b></summary>

Count the lines without the header.

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
bcftools view -H ____ | wc -l
```

Run it on both files.

</details>

<br>

**Q4.2** &nbsp; Which variant is in the filtered file but not in the SNP file? Was it a poor-quality call?

<details>
<summary>💡 <b>Hint</b></summary>

Print both files with the `bcftools query` command from section 3. Then look at QUAL and DP for the variant that is missing.

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
bcftools query -f '%POS\t%REF\t%ALT\t%QUAL\t%INFO/DP\n' ____
```

Run it on both files and compare.

</details>

<br>

**Q4.3** &nbsp; A QUAL of 30 means a 1 in 1000 chance that the call is wrong. What does a QUAL of 20 mean?

<details>
<summary>💡 <b>Hint</b></summary>

Error probability = 10^(-QUAL/10).

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
awk 'BEGIN {print 10^(-____/10)}'
```

</details>

<br>

**Q4.4** &nbsp; A variant has QUAL = 45 and DP = 8. Does it pass the filter `-e 'QUAL<30 || DP<10'`? What would happen if you used `&&` (and) instead of `||` (or)?

<details>
<summary>💡 <b>Hint</b></summary>

Test each half of the condition on its own first. Then combine them with *or*, and after that with *and*.

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
awk 'BEGIN {QUAL=____; DP=____; if (QUAL<30 || DP<10) print "removed"; else print "kept"}'
```

Run it once as shown. Then change `||` to `&&` and run it again.

</details>

<br>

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

**Q5.1** &nbsp; How many SNPs are listed now? How many of them pass the filter QUAL ≥ 30 and DP ≥ 10?

<details>
<summary>💡 <b>Hint</b></summary>

Go through the rows one at a time and check the QUAL and DP columns.

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
bcftools view -H ____ | wc -l

bcftools view -H -e 'QUAL<____ || DP<____' SRR11140746.mixed.vcf.gz | wc -l
```

The first command counts all SNPs. The second counts those that pass.

</details>

<br>

**Q5.2** &nbsp; For each SNP that fails, say whether it fails on QUAL, on DP, or on both.

<details>
<summary>💡 <b>Hint</b></summary>

Compare each value with the cut-offs. Read the `<` sign carefully.

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
bcftools query -i 'QUAL<____ || DP<____' -f '%POS\tQUAL=%QUAL\tDP=%INFO/DP\n' SRR11140746.mixed.vcf.gz
```

This prints only the SNPs that fail.

</details>

<br>

**Q5.3** &nbsp; Use DP4 to calculate the alternate allele fraction at position **11335**.

<details>
<summary>💡 <b>Hint</b></summary>

DP4 is ref-forward, ref-reverse, alt-forward, alt-reverse.

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
bcftools query -i 'POS=____' -f '%INFO/DP4\n' SRR11140746.mixed.vcf.gz

awk 'BEGIN {print (____ + ____) / (____ + ____ + ____ + ____)}'
```

Alternate reads go on top. All four DP4 numbers go below.

</details>

<br>

**Q5.4** &nbsp; The genotype at 11335 is `0/1`, which means heterozygous in a human. What could it mean in a virus?

<details>
<summary>💡 <b>Hint</b></summary>

One virus particle has one genome copy. How many virus particles are in a sample?

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
bcftools query -i 'POS=____' -f 'DP4=%INFO/DP4\tGT=[%GT]\n' SRR11140746.mixed.vcf.gz
```

Look at the read counts and the genotype together.

</details>

<br>

**Q5.5** &nbsp; Why was 11335 not reported in section 3?

<details>
<summary>💡 <b>Hint</b></summary>

Compare the `bcftools call` commands in sections 3 and 5. Which option is different?

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
bcftools view -h ____ | grep 'bcftools_callCommand'
```

Each VCF header records the command that made the file. Compare the two.

</details>

<br>

**Q5.6** &nbsp; A **transition** is A↔G or C↔T. Any other change is a **transversion**. How many of each are in this SNP list? Check your answer with `bcftools stats SRR11140746.mixed.vcf.gz | grep TSTV`.

<details>
<summary>💡 <b>Hint</b></summary>

Write down the REF and ALT base for each SNP. Then sort the pairs into the two groups.

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
bcftools query -f '%REF>%ALT\n' ____ | sort | uniq -c
```

This counts each type of change. You decide which are transitions.

</details>

<br>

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

**Q6.1** &nbsp; How long is the consensus? Why is it not the same length as the reference?

<details>
<summary>💡 <b>Hint</b></summary>

Which of your filtered variants changes the length of the sequence?

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
grep -v '>' ____ | tr -d '\n' | wc -c
```

Run it on the consensus and then on `ref.fa`.

</details>

<br>

**Q6.2** &nbsp; How many `N` bases does it contain, and what do they mean?

<details>
<summary>💡 <b>Hint</b></summary>

Look at the condition in the `awk` command that made the `.bed` file.

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
grep -v '>' SRR11140746.consensus.fa | tr -cd '____' | wc -c
```

</details>

<br>

**Q6.3** &nbsp; What would go wrong if we did not mask low-depth positions?

<details>
<summary>💡 <b>Hint</b></summary>

Which base would be written at a position that has no reads?

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
bcftools consensus -f ref.fa ____ | grep -v '>' | tr -cd 'N' | wc -c
```

This builds a consensus **without** masking and counts the `N` bases. Fill in the filtered file.

</details>

<br>

**Q6.4** &nbsp; Why do we use the filtered file here, and not the SNP-only file?

<details>
<summary>💡 <b>Hint</b></summary>

Think about your answer to Q4.2.

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
bcftools consensus -f ref.fa ____ | grep -v '>' | tr -d '\n' | wc -c
```

This builds a consensus from the SNP-only file and prints its length. Compare it with Q6.1.

</details>

<br>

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
<summary>💻 <b>Command hint: the full pipeline with blanks</b></summary>

```bash
bwa mem -t 4 -R '@RG\tID:____\tSM:____\tPL:illumina' \
  ref.fa ____ ____ > SRR11140750.sam
samtools view -b ____ > SRR11140750.bam
samtools sort ____ -o SRR11140750.querysort.bam SRR11140750.bam
samtools fixmate ____ SRR11140750.querysort.bam SRR11140750.fixmate.bam
samtools sort -o SRR11140750.positionsort.bam ____
samtools ____ SRR11140750.positionsort.bam SRR11140750.markdup.bam
samtools index ____

bcftools mpileup -d 10000 -Ou -f ____ SRR11140750.markdup.bam \
  | bcftools call --ploidy ____ -mv -Oz -o SRR11140750.vcf.gz
bcftools index -f SRR11140750.vcf.gz

bcftools filter -e '____' SRR11140750.vcf.gz -Oz -o SRR11140750.filtered.vcf.gz
bcftools index -f SRR11140750.filtered.vcf.gz

bcftools view -v ____ SRR11140750.filtered.vcf.gz -Oz -o SRR11140750.snps.vcf.gz
bcftools index -f SRR11140750.snps.vcf.gz
```

Each `____` stands for a file name, an option or a setting that you used in sections 2 to 4.

</details>

<details>
<summary>📁 <b>Checkpoint:</b> files you should have now</summary>

- `SRR11140750.markdup.bam`
- `SRR11140750.vcf.gz`
- `SRR11140750.filtered.vcf.gz`
- `SRR11140750.snps.vcf.gz`

</details>

### ✏️ Questions

**Q7.1** &nbsp; How many read pairs does this sample have? What are the mean depth and the percentage of the genome covered?

<details>
<summary>💡 <b>Hint</b></summary>

Use the same commands as in Q1.2 and Q2.5.

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
zcat ____ | wc -l

samtools coverage ____ | cut -f____,____
```

Divide the first result by 4.

</details>

<br>

**Q7.2** &nbsp; How many variants are in the **unfiltered** file? How many are SNPs?

<details>
<summary>💡 <b>Hint</b></summary>

Use the same commands as in Q3.1.

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
bcftools view -H ____ | wc -l

bcftools view -H -v ____ ____ | wc -l
```

</details>

<br>

**Q7.3** &nbsp; How many variants remain after filtering?

<details>
<summary>💡 <b>Hint</b></summary>

Use the same command as in Q7.2, but on the filtered file.

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
bcftools view -H ____ | wc -l
```

</details>

<br>

**Q7.4** &nbsp; How many of the unfiltered SNPs have QUAL ≥ 30? What does this tell you about using QUAL alone as a filter?

<details>
<summary>💡 <b>Hint</b></summary>

`-i` includes the variants that match a condition. Also look at DP4 for these SNPs.

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
bcftools view -H -v snps -i 'QUAL>=____' SRR11140750.vcf.gz | wc -l

bcftools view -v snps -i 'QUAL>=____' SRR11140750.vcf.gz | bcftools query -f '%POS\t%INFO/DP4\n'
```

The second command shows how many reads support each of these SNPs.

</details>

<br>

**Q7.5** &nbsp; Look at position 17373 in the unfiltered file. How many reads cover it, and what do they show? Do you think this SNP is real?

<details>
<summary>💡 <b>Hint</b></summary>

Print the DP and DP4 values with `bcftools query`. Then compare with what you found at this position in section 3.

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
bcftools query -i 'POS=____' -f '%POS\t%REF\t%ALT\t%QUAL\t%INFO/DP\t%INFO/DP4\n' ____
```

Then run it on `SRR11140746.vcf.gz` and compare.

</details>

<br>

**Q7.6** &nbsp; A classmate says: "The filtered file is empty, so the swab virus is identical to the reference." Are they right?

<details>
<summary>💡 <b>Hint</b></summary>

What does a variant need in order to pass the filter? Does this sample have enough reads for that?

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
samtools depth -a ____ | awk '$3>=____' | wc -l
```

This counts the positions with **enough** depth to pass the filter. Compare it with the genome length.

</details>

<br>

**Q7.7** &nbsp; In section 6, every position with a depth below 10 became `N`. Count these positions for this sample. What percentage of the genome would be `N`? Would you use such a consensus to assign a lineage?

<details>
<summary>💡 <b>Hint</b></summary>

Use the same idea as in section 6. Then divide by the genome length.

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
samtools depth -a -J ____ | awk '$3<____' | wc -l

awk 'BEGIN {print 100 * ____ / ____}'
```

The second command works out the percentage: your count, then the genome length.

</details>

<br>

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

**Q8.1** &nbsp; How many variants are shared, and how many are found in only one sample?

<details>
<summary>💡 <b>Hint</b></summary>

`compare/README.txt` explains what each output file contains.

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
bcftools view -H compare/____.vcf | wc -l
```

Run it for each numbered file. `compare/README.txt` tells you which is which.

</details>

<br>

**Q8.2** &nbsp; Now compare the filtered variants of SRR11140746 with the **unfiltered** variants of the swab, SRR11140750. Are the variants from the cell-grown virus also seen in the swab?

<details>
<summary>💡 <b>Hint</b></summary>

Run `bcftools isec` again with a new output folder. Give it the filtered file of SRR11140746 first and the unfiltered swab file second.

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
bcftools isec -p compare_swab ____ ____

bcftools query -f '%POS\t%REF\t%ALT\n' compare_swab/____.vcf
```

The second command lists the shared variants. Fill in the number of the right file.

</details>

<br>

**Q8.3** &nbsp; Look for a mixture at position 11335 in SRR11140748, using the method from section 5. What is the alternate allele fraction? How does it compare with SRR11140746?

<details>
<summary>💡 <b>Hint</b></summary>

Use the commands from section 5 with the new sample name. Then calculate the fraction from DP4, as in Q5.3.

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
bcftools mpileup -d 10000 -Ou -f ref.fa ____ \
  | bcftools call -mv \
  | bcftools query -i 'POS=____' -f '%REF\t%ALT\t%INFO/DP4\n'

awk 'BEGIN {print (____ + ____) / (____ + ____ + ____ + ____)}'
```

Then calculate the fraction from DP4, as in Q5.3.

</details>

<br>

**Q8.4** &nbsp; Do the swab reads show the alternate base at 11335? Can you conclude that the mixture was absent from the patient?

<details>
<summary>💡 <b>Hint</b></summary>

Count the reads that show each base. Then ask yourself how many reads you would need to be sure of seeing a rare base.

</details>

<details>
<summary>💻 <b>Command hint</b></summary>

```bash
bcftools mpileup -a AD -d 10000 -Ou -f ref.fa -r NC_045512.2:____ ____ \
  | bcftools query -f '%POS\t%REF\t%ALT\tDP=%INFO/DP\tAD=[%AD]\n'
```

AD is the number of reads for each base, in the order REF, ALT.

</details>

<br>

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

You have reached the end of the practical.

**[📘 Back to the tutorial](variant_calling_tutorial.md)**
