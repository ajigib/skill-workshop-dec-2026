Day 3 Exercises: Core Unix Utilities

**Tools practiced:** `grep`, `awk`, `sed`, `cut`, `paste`, `sort`, `uniq`, `comm`, `wc`

**Files used:** `sequence2.fasta`, `expression.tsv`, `regions.bed`, `annotations.gtf`, `variants.vcf`, `data.csv`, `comm_file1.txt`, `comm_file2.txt`, `merge_file1.txt`, `merge_file2.txt`, `reads.fastq`, `log_file.txt`

**How to use:** Try each exercise yourself first. Click **Show answer** to check your command and expected output.

---

## Part 1: One tool at a time

### Exercise 1: grep
Print only the FASTA header lines from `sequence2.fasta`.

<details>
<summary>Show answer</summary>

```bash
grep "^>" sequence2.fasta
```
```
output

>gene123
>geneA
>geneB
>geneXYZ
```
</details>

### Exercise 2: grep and case
a) From `log_file.txt`, print the lines that contain the word `ERROR`.
b) Now search again, ignoring letter case. Which extra line appears?

<details>
<summary>Show answer</summary>

```bash
grep "ERROR" log_file.txt
grep -i "error" log_file.txt
```
```
output

[2025-02-01 08:13:17] ERROR: TrimGalore exited with code 1 for Sample 12003
[2025-02-01 08:15:11] ERROR: Genome reference version incompatible for Sample 128991
[2025-02-01 08:17:36] ERROR: Cannot compute gene-level summary for Sample 55124
```

With `-i`, one extra line is matched because it contains `errors`:

```
[2025-02-01 08:18:30] Completed workflow with 2 critical errors and 4 failed steps.
```
</details>

### Exercise 3: awk filtering
From `expression.tsv`, print the gene name (column 1) and logFC (column 5) for rows where logFC is greater than 1.

<details>
<summary>Show answer</summary>

```bash
awk '$5 > 1 {print $1, $5}' expression.tsv
```
```
output

gene_id logFC
BRCA1 2.1
TP53 8.2
EGFR 1.4
```

Note: the header line `gene_id logFC` is also printed, because `logFC` is text and awk compares it as a string with `1`.
</details>

### Exercise 4: awk calculation
Add a new column to `regions.bed` showing the length of each interval (end − start).

<details>
<summary>Show answer</summary>

```bash
awk '{print $0 "\t" $3 - $2}' regions.bed
```
```
output

chr1	1000	1500	500
chr1	2000	2600	600
chr2	3000	3300	300
chr2	100	500	400
chr3	5000	8000	3000
```
</details>

### Exercise 5: sed
a) Remove the `chr` prefix from `regions.bed`.
b) Delete all header lines (starting with `#`) from `variants.vcf`.

<details>
<summary>Show answer</summary>

```bash
sed 's/^chr//' regions.bed
sed '/^#/d' variants.vcf
```
```
output

1	1000	1500
1	2000	2600
2	3000	3300
2	100	500
3	5000	8000
chr1	10500	.	A	G	40	PASS	DP=12
chr1	10520	rs123	C	T	99	PASS	DP=20
chr2	9999	.	G	A	5	LowQual	DP=3
```
</details>

### Exercise 6: cut
Extract the `Species` column (column 2) from the comma-separated file `data.csv`.

<details>
<summary>Show answer</summary>

```bash
cut -d',' -f2 data.csv
```
</details>

### Exercise 7: paste
Combine `merge_file1.txt` (gene names) and `merge_file2.txt` (values) side by side into a tab-separated table.

<details>
<summary>Show answer</summary>

```bash
paste -d'\t' merge_file1.txt merge_file2.txt
```
```
output

BRCA1	12.45
BRCA2	5.67
TP53	89.12
MYC	34.55
EGFR	22.80
```
</details>

### Exercise 8: sort
Sort `regions.bed` by chromosome, then by start position (numerically).

<details>
<summary>Show answer</summary>

```bash
sort -k1,1 -k2,2n regions.bed
```
```
output

chr1	1000	1500
chr1	2000	2600
chr2	100	500
chr2	3000	3300
chr3	5000	8000
```
</details>

### Exercise 9: uniq
Count how many regions are on each chromosome in `regions.bed`.

<details>
<summary>Show answer</summary>

```bash
cut -f1 regions.bed | sort | uniq -c
```
```
output

      2 chr1
      2 chr2
      1 chr3
```
</details>

### Exercise 10: comm
a) Compare `comm_file1.txt` and `comm_file2.txt`. Which genes are only in file 2 (column 2)?
b) Now show only the genes found in both files.

<details>
<summary>Show answer</summary>

```bash
comm comm_file1.txt comm_file2.txt
comm -12 comm_file1.txt comm_file2.txt
```
```
output

ALK
		BRCA1
BRCA2
		EGFR
	FBXW7
		KRAS
		MYC
	PIK3CA
		TP53
```

a) Genes only in file 2 (one tab of indent): `FBXW7` and `PIK3CA`.

```
output

BRCA1
EGFR
KRAS
MYC
TP53
```

b) The shared genes, as shown above.
</details>

### Exercise 11: wc
a) Count the reads in `reads.fastq`.
b) Count how many `gene` features are in `annotations.gtf`.
c) Find the length of the longest line in `sequence2.fasta`.

<details>
<summary>Show answer</summary>

```bash
wc -l reads.fastq | awk '{print $1/4}'
awk '$3=="gene"' annotations.gtf | wc -l
wc -L sequence2.fasta
```
```
output

3
3
28 sequence2.fasta
```
</details>

---

## Part 2: Challenges (combine the tools)

### Challenge 1
How many features of each type (`gene`, `exon`) are in `annotations.gtf`?

<details>
<summary>Show answer</summary>

```bash
cut -f3 annotations.gtf | sort | uniq -c
```
```
output

      4 exon
      3 gene
```
</details>

### Challenge 2
From `variants.vcf`, remove the header lines, then print only the chromosome and position (columns 1 and 2).

<details>
<summary>Show answer</summary>

```bash
sed '/^#/d' variants.vcf | cut -f1,2
```
```
output

chr1	10500
chr1	10520
chr2	9999
```
</details>

### Challenge 3
Which species in `data.csv` appear in **more than one** sample?

<details>
<summary>Show answer</summary>

```bash
cut -d',' -f2 data.csv | sort | uniq -d
```
```
output

Homo_sapiens
Mus_musculus
```
</details>

---

## Bonus: Explain this command

What does the following command do? Explain each part of the pipe.

```bash
grep ">" sequence.fasta | wc -l
```

<details>
<summary>Show answer</summary>

- `grep ">" sequence.fasta` prints every FASTA header line (each one begins with `>`).
- `|` sends that output into the next command.
- `wc -l` counts the lines it receives, which is the number of headers.
- Each header is one sequence, so the output is the number of sequences in the file. For the *Adineta vaga* genome this is **6**.
</details>
