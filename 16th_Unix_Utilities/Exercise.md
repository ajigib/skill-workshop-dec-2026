# Day 3 Exercises: Core Unix Utilities

**Tools practiced:** `grep`, `awk`, `sed`, `cut`, `paste`, `sort`, `uniq`, `comm`, `wc`

**Files used:** `sequence2.fasta`, `expression.tsv`, `regions.bed`, `annotations.gtf`, `variants.vcf`, `data.csv`, `comm_file1.txt`, `comm_file2.txt`, `merge_file1.txt`, `merge_file2.txt`, `reads.fastq`, `log_file.txt`

---

## Part 1: One tool at a time

### Exercise 1: grep
Print only the FASTA header lines from `sequence2.fasta`.

### Exercise 2: grep and case
a) From `log_file.txt`, print the lines that contain the word `ERROR`.
b) Now search again, ignoring letter case. Which extra line appears?

### Exercise 3: awk filtering
From `expression.tsv`, print the gene name (column 1) and logFC (column 5) for rows where logFC is greater than 1.

### Exercise 4: awk calculation
Add a new column to `regions.bed` showing the length of each interval (end − start).

### Exercise 5: sed
a) Remove the `chr` prefix from `regions.bed`.
b) Delete all header lines (starting with `#`) from `variants.vcf`.

### Exercise 6: cut
Extract the `Species` column (column 2) from the comma-separated file `data.csv`.

### Exercise 7: paste
Combine `merge_file1.txt` (gene names) and `merge_file2.txt` (values) side by side into a tab-separated table.

### Exercise 8: sort
Sort `regions.bed` by chromosome, then by start position (numerically).

### Exercise 9: uniq
Count how many regions are on each chromosome in `regions.bed`.

### Exercise 10: comm
a) Compare `comm_file1.txt` and `comm_file2.txt`. Which genes are only in file 2 (column 2)?
b) Now show only the genes found in both files.

### Exercise 11: wc
a) Count the reads in `reads.fastq`.
b) Count how many `gene` features are in `annotations.gtf`.
c) Find the length of the longest line in `sequence2.fasta`.

---

## Part 2: Challenges (combine the tools)

### Challenge 1
How many features of each type (`gene`, `exon`) are in `annotations.gtf`?

### Challenge 2
From `variants.vcf`, remove the header lines, then print only the chromosome and position (columns 1 and 2).

### Challenge 3
Which species in `data.csv` appear in **more than one** sample?

---

## Bonus: Explain this command

What does the following command do? Explain each part of the pipe.

```bash
grep ">" sequence.fasta | wc -l
```


