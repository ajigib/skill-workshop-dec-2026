# Day 3 Solutions: Core Unix Utilities

Solutions for `Day3_Exercises.md`.

**Tools practiced:** `grep`, `awk`, `sed`, `cut`, `paste`, `sort`, `uniq`, `comm`, `wc`

---

## Part 1: One tool at a time

### Exercise 1: grep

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

Explanation:
- `^>` → lines that **start with** `>` (FASTA headers).

---

### Exercise 2: grep and case

a)
```bash
grep "ERROR" log_file.txt
```
```
output

[2025-02-01 08:13:17] ERROR: TrimGalore exited with code 1 for Sample 12003
[2025-02-01 08:15:11] ERROR: Genome reference version incompatible for Sample 128991
[2025-02-01 08:17:36] ERROR: Cannot compute gene-level summary for Sample 55124
```

b)
```bash
grep -i "error" log_file.txt
```

With `-i`, one extra line appears because it contains the word `errors`:

```
[2025-02-01 08:18:30] Completed workflow with 2 critical errors and 4 failed steps.
```

Explanation:
- `grep` is case-sensitive by default.
- `-i` ignores letter case.

---

### Exercise 3: awk filtering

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

Explanation:
- `$5 > 1` → condition on column 5
- `{print $1, $5}` → print gene name and logFC
- The header line `gene_id logFC` is also printed, because `logFC` is text and awk compares it as a string with `1`.

---

### Exercise 4: awk calculation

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

Explanation:
- `$0` → the whole line
- `$3 - $2` → end minus start
- `"\t"` → adds a tab before the new column.

---

### Exercise 5: sed

a)
```bash
sed 's/^chr//' regions.bed
```
```
output

1	1000	1500
1	2000	2600
2	3000	3300
2	100	500
3	5000	8000
```

b)
```bash
sed '/^#/d' variants.vcf
```
```
output

chr1	10500	.	A	G	40	PASS	DP=12
chr1	10520	rs123	C	T	99	PASS	DP=20
chr2	9999	.	G	A	5	LowQual	DP=3
```

Explanation:
- `s/^chr//` → substitute `chr` at the start of a line with nothing
- `/^#/d` → delete lines that start with `#`.

---

### Exercise 6: cut

```bash
cut -d',' -f2 data.csv
```
```
output

Species
Homo_sapiens
Mus_musculus
Arabidopsis_thaliana
Escherichia_coli
Danio_rerio
Saccharomyces_cerevisiae
Homo_sapiens
Bacillus_subtilis
Mus_musculus
Homo_sapiens
```

Explanation:
- `-d','` → comma delimiter
- `-f2` → second column.

---

### Exercise 7: paste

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

Explanation:
- `paste` joins the files line by line
- `-d'\t'` → tab-separated output.

---

### Exercise 8: sort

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

Explanation:
- `-k1,1` → sort by chromosome (column 1)
- `-k2,2n` → then by start position (column 2), numerically.

---

### Exercise 9: uniq

```bash
cut -f1 regions.bed | sort | uniq -c
```
```
output

      2 chr1
      2 chr2
      1 chr3
```

Explanation:
- `cut -f1` → chromosome column
- `sort` → groups identical values together (required before `uniq`)
- `uniq -c` → counts each value.

---

### Exercise 10: comm

a)
```bash
comm comm_file1.txt comm_file2.txt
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

Genes only in file 2 (column 2, one tab of indent): `FBXW7` and `PIK3CA`.

b)
```bash
comm -12 comm_file1.txt comm_file2.txt
```
```
output

BRCA1
EGFR
KRAS
MYC
TP53
```

Explanation:
- Column 1 = only in file 1, column 2 = only in file 2, column 3 = in both
- `-12` → hide columns 1 and 2, leaving only the shared genes.

---

### Exercise 11: wc

a)
```bash
wc -l reads.fastq | awk '{print $1/4}'
```
```
output

3
```

b)
```bash
awk '$3=="gene"' annotations.gtf | wc -l
```
```
output

3
```

c)
```bash
wc -L sequence2.fasta
```
```
output

28 sequence2.fasta
```

Explanation:
- a) FASTQ has 4 lines per read, so lines ÷ 4 = reads
- b) `awk` keeps the gene rows and `wc -l` counts them
- c) `-L` gives the length of the longest line.

---

## Part 2: Challenges

### Challenge 1

```bash
cut -f3 annotations.gtf | sort | uniq -c
```
```
output

      4 exon
      3 gene
```

Explanation:
- `cut -f3` → feature type column
- `sort | uniq -c` → count each type.

---

### Challenge 2

```bash
sed '/^#/d' variants.vcf | cut -f1,2
```
```
output

chr1	10500
chr1	10520
chr2	9999
```

Explanation:
- `sed '/^#/d'` removes the header lines
- `cut -f1,2` keeps chromosome and position.

---

### Challenge 3

```bash
cut -d',' -f2 data.csv | sort | uniq -d
```
```
output

Homo_sapiens
Mus_musculus
```

Explanation:
- `cut` → species column
- `sort` → groups identical species together
- `uniq -d` → prints only values that appear more than once.

---

## Bonus: Explain this command

```bash
grep ">" sequence.fasta | wc -l
```

- `grep ">" sequence.fasta` prints every FASTA header line (each one begins with `>`).
- `|` sends that output into the next command.
- `wc -l` counts the lines it receives, which is the number of headers.
- Each header is one sequence, so the output is the number of sequences in the file. For the *Adineta vaga* genome this is **6**.
