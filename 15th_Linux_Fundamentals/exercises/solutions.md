# Day 2: Practice Session Solutions

**Skill India 2026 — Linux Fundamentals**

Every command below was run against the supplied dataset, and the outputs shown are the real ones. If your answer differs, check first that you are in `data-shell` — run `pwd`.

> There is usually more than one correct command. If yours produced the right answer by a different route, it is right.

---

## Session 1 — Finding your way around

**1.1** Print your current working directory.

```bash
pwd
```

**1.2** List everything, including hidden files.

```bash
ls -a
```

**1.3** Long format with readable sizes.

```bash
ls -lh molecules/
```

**1.4** Count files in `hospital_records/`.

```bash
ls hospital_records/ | wc -l
```
```
147
```

**1.5** Go in, confirm, come back in one command.

```bash
cd coronavirus/sequences/
pwd
cd ../..
```

`cd -` also works for the return trip, and takes you back to wherever you were previously.

**1.6** List `run2` without moving.

```bash
ls sequencing/run2/
```
```
sampleE_1.fq.gz  sampleE_2.fq.gz  sampleF_1.fq.gz  sampleF_2.fq.gz
```

**1.7** Read the dataset README.

```bash
cat README.txt
```

It describes `covid19`, `molecules` and `sequencing`. In this copy **`covid19` is named `coronavirus`**. This is worth noticing: documentation drifting out of step with the actual files is extremely common in real projects, and checking the two against each other is a good habit.

---

## Session 2 — Building a project

**2.1** Create the structure in one command.

```bash
mkdir -p ~/day2_project/{data,results,scripts}
```

The braces are brace expansion: the shell turns this into three separate paths before `mkdir` ever runs.

**2.2** Confirm the structure.

```bash
cd ~/day2_project
ls -R
```

**2.3** Empty script file.

```bash
touch scripts/analysis.sh
```

**2.4** Write a line into `README.txt`.

```bash
echo "Skill India 2026 - Day 2" > README.txt
```

**2.5** Append and check.

```bash
echo "Participant: Your Name" >> README.txt
cat README.txt
```
```
Skill India 2026 - Day 2
Participant: Your Name
```

Using `>` for the second line would have wiped the first.

**2.6** Heredoc.

```bash
cat > notes.txt << 'EOF'
Learned how to navigate the file system with cd and pwd
Learned absolute versus relative paths
Learned to create files with touch and echo
EOF

cat notes.txt
```

**2.7 to 2.9** Copy, rename, move.

```bash
cp README.txt README_backup.txt
mv README_backup.txt README_15dec.txt
mv README_15dec.txt results/
ls results/
```

**2.10** Copy a directory.

```bash
cp -r ~/path/to/data-shell/molecules data/
ls data/molecules/
```

The `-r` flag is required. Without it `cp` refuses, because copying a directory means copying everything inside it.

**2.11** Preview, then delete.

```bash
ls notes.txt
rm -i notes.txt
```

---

## Session 3 — Wildcard practice

**3.1** All PDB files.

```bash
ls molecules/*.pdb
```
```
molecules/cubane.pdb   molecules/methane.pdb  molecules/pentane.pdb
molecules/ethane.pdb   molecules/octane.pdb   molecules/propane.pdb
```
**6 files.**

**3.2** Starting with `p`.

```bash
ls molecules/p*.pdb
```
```
molecules/pentane.pdb  molecules/propane.pdb
```
**2 files.**

**3.3** Exactly three characters before `ane.pdb`.

```bash
ls molecules/???ane.pdb
```
```
molecules/cubane.pdb  molecules/ethane.pdb  molecules/octane.pdb
```
**3 files.** Each `?` matches exactly one character: `cub`, `eth`, `oct`.

**3.4** Matches `methane` and `pentane` but not `ethane`.

```bash
ls molecules/????ane.pdb
```
```
molecules/methane.pdb  molecules/pentane.pdb  molecules/propane.pdb
```

Four `?` marks match `meth`, `pent` and `prop`. `ethane` has only three characters before `ane`, so it is excluded. `propane` also matches, which the question allows.

**3.5** FASTA files.

```bash
ls coronavirus/sequences/*.fa
```
**5 files.**

**3.6** Forward reads across both runs.

```bash
ls sequencing/run*/*_1.fq.gz
```
```
sequencing/run1/sampleA_1.fq.gz  sequencing/run1/sampleD_1.fq.gz
sequencing/run1/sampleB_1.fq.gz  sequencing/run2/sampleE_1.fq.gz
sequencing/run1/sampleC_1.fq.gz  sequencing/run2/sampleF_1.fq.gz
```
**6 files.** Two wildcards in one path: `run*` matches both run directories, `*_1` matches the forward reads inside them.

**3.7** Reverse reads in `run1` only.

```bash
ls sequencing/run1/*_2.fq.gz
```
**4 files.**

**3.8** Hospital records from 2005.

```bash
ls hospital_records/*2005*
```
**7 files.**

**3.9** Region Y56, any year.

```bash
ls hospital_records/*Y56*
```
**21 files.**

**3.10** Count the 2010 files.

```bash
ls hospital_records/*2010* | wc -l
```
```
7
```

---

## Session 4 — Reading files safely

**4.1** Print `methane.pdb`.

```bash
cat molecules/methane.pdb
```
**9 lines.**

**4.2** First 2 lines of a FASTA file.

```bash
head -n 2 coronavirus/sequences/india_sequences.fa
```
```
>IN01/ARTIC/medaka MN908947.3
ATTAAAGGTTTATACCTTCCCAGGTAACAAACCAACCAACTTTCGATCTCTTGTAGATCT...
```

Do not use `cat`: the file is about 1.4 MB of sequence and will flood the terminal. The second line alone is tens of thousands of characters.

**4.3** Last 3 lines.

```bash
tail -n 3 coronavirus/variants/uk_variants.csv
```

**4.4** Paginated viewer.

```bash
less coronavirus/sequences/switzerland_sequences.fa
```
Press `q` to quit. Arrow keys and Page Up / Page Down scroll; `/pattern` searches.

**4.5** Line counts of all PDB files.

```bash
wc -l molecules/*.pdb
```
```
  20 molecules/cubane.pdb
  12 molecules/ethane.pdb
   9 molecules/methane.pdb
  30 molecules/octane.pdb
  21 molecules/pentane.pdb
  15 molecules/propane.pdb
 107 total
```
**`octane.pdb` is longest, at 30 lines.** That makes sense chemically — octane has the most atoms, and each atom is one line.

**4.6** Lines versus samples.

```bash
wc -l coronavirus/variants/india_variants.csv
```
```
49 coronavirus/variants/india_variants.csv
```
**49 lines, but 48 samples** — line 1 is the header `Sample,clade`.

**4.7** Find Alpha lines.

```bash
grep "Alpha" coronavirus/variants/india_variants.csv
```

**4.8** Count with a `grep` option.

```bash
grep -c "Alpha" coronavirus/variants/india_variants.csv
```
```
7
```
`grep -c` counts directly, so no pipe into `wc -l` is needed.

**4.9** Peek inside a compressed file.

```bash
zcat sequencing/run1/sampleA_1.fq.gz | head -4
```

`zcat` decompresses to the screen without creating an uncompressed file on disk. On macOS you may need `gzcat`.

**4.10** Sample metadata.

```bash
cat sequencing/sample_metadata.csv
grep "treated" sequencing/sample_metadata.csv
```
```
C,treated
D,treated
F,treated
```
**Samples C, D and F are treated.**

---

## Session 5 — Redirection and pipes

**5.1** Save a listing.

```bash
ls -l molecules/ > ~/day2_output/molecule_list.txt
cat ~/day2_output/molecule_list.txt
```

**5.2** Save line counts.

```bash
wc -l molecules/*.pdb > ~/day2_output/counts.txt
```

**5.3** Append the variant counts.

```bash
wc -l coronavirus/variants/*.csv >> ~/day2_output/counts.txt
cat ~/day2_output/counts.txt
```

The file now holds both blocks. With `>` the first block would have been destroyed.

**5.4** Count PDB files.

```bash
ls molecules/*.pdb | wc -l
```
```
6
```

**5.5** Count sequences in the India FASTA.

```bash
grep "^>" coronavirus/sequences/india_sequences.fa | wc -l
```
```
48
```

The `^` anchors the match to the start of the line, so a `>` appearing elsewhere would not be counted. In FASTA format every sequence begins with exactly one header line, so counting headers counts sequences.

**5.6** All five countries.

```bash
grep -c "^>" coronavirus/sequences/india_sequences.fa
grep -c "^>" coronavirus/sequences/ireland_sequences.fa
grep -c "^>" coronavirus/sequences/southafrica_sequences.fa
grep -c "^>" coronavirus/sequences/switzerland_sequences.fa
grep -c "^>" coronavirus/sequences/uk_sequences.fa
```

| Country | Sequences |
|---------|-----------|
| India | 48 |
| Ireland | 48 |
| South Africa | 45 |
| **Switzerland** | **59** |
| UK | 48 |

**Switzerland has the most.**

**5.7** 2005 records in one pipeline.

```bash
ls hospital_records/ | grep "2005" | wc -l
```
```
7
```

Three stages: list the filenames, keep those containing 2005, count what is left.

**5.8** Sort by line count.

```bash
wc -l molecules/*.pdb | sort -n
```
```
   9 molecules/methane.pdb
  12 molecules/ethane.pdb
  15 molecules/propane.pdb
  20 molecules/cubane.pdb
  21 molecules/pentane.pdb
  30 molecules/octane.pdb
 107 total
```

`sort -n` sorts numerically. Plain `sort` would put 12 before 9, because alphabetically "1" comes before "9".

**5.9** Combine all variant files.

```bash
cat coronavirus/variants/*.csv > ~/day2_output/all_variants.csv
wc -l ~/day2_output/all_variants.csv
```
```
256 /home/you/day2_output/all_variants.csv
```

**5.10** Count Alpha across all countries.

```bash
grep -c "Alpha" ~/day2_output/all_variants.csv
```
```
38
```

**5.11** Save the Alpha lines.

```bash
grep "Alpha" ~/day2_output/all_variants.csv > ~/day2_output/alpha_samples.csv
wc -l ~/day2_output/alpha_samples.csv
```

---

## Session 6 — Challenge: a full mini-pipeline

**6.1** Create the project.

```bash
mkdir -p ~/variant_summary/{data,results,scripts}
```

**6.2** Copy the data in.

```bash
cp coronavirus/variants/*.csv ~/variant_summary/data/
```

**6.3** Confirm.

```bash
ls ~/variant_summary/data/ | wc -l
wc -l ~/variant_summary/data/*.csv | tail -1
```
```
5
 256 total
```

**6.4** Combine.

```bash
cd ~/variant_summary
cat data/*.csv > results/all_variants.csv
```

**6.5** Remove the repeated headers.

```bash
grep -v "^Sample,clade" results/all_variants.csv > results/samples_only.csv
```

`grep -v` inverts the match, keeping every line that does **not** match. Because all five files were concatenated, the header line appeared five times; this removes all five.

**6.6** Count the real rows.

```bash
wc -l results/samples_only.csv
```
```
251 results/samples_only.csv
```

**251 samples.** That is 256 lines minus the 5 header lines, one per country file.

Check it against the per-country counts:

```bash
for f in data/*.csv; do echo -n "$f: "; grep -vc "^Sample,clade" "$f"; done
```

| Country | Variant rows | FASTA sequences |
|---------|--------------|-----------------|
| India | 48 | 48 |
| Ireland | 48 | 48 |
| South Africa | 48 | **45** |
| Switzerland | 59 | 59 |
| UK | 48 | 48 |
| **Total** | **251** | **248** |

The variant rows add up to 251, which matches. But compare them with the sequence counts from exercise 5.6 and **South Africa has 48 variant rows and only 45 sequences.**

This is worth pausing on. Two files that describe the same samples do not agree, and nothing in either file warns you about it. In a real analysis that mismatch would surface much later, as a confusing error in a tool that expected the two to line up. Counting both and comparing them takes ten seconds and is the kind of check that saves a project. Never assume two data sources match — count them.

**6.7** Alpha samples.

```bash
grep "Alpha" results/samples_only.csv > results/alpha.csv
wc -l results/alpha.csv
```
```
38 results/alpha.csv
```

**6.8** Indian samples.

```bash
grep -c "^IN" results/samples_only.csv
```
```
48
```

The `^` matters. Without it, `grep -c "IN"` would also match any line with "IN" anywhere in it.

**6.9** Build the summary.

```bash
echo "Variant Summary - Skill India 2026" > results/summary.txt
echo "Total samples: $(grep -c . results/samples_only.csv)" >> results/summary.txt
echo "Alpha samples: $(grep -c Alpha results/samples_only.csv)" >> results/summary.txt
echo "Indian samples: $(grep -c '^IN' results/samples_only.csv)" >> results/summary.txt
```

The `$( )` syntax is command substitution: the command inside runs first, and its output is placed into the line. A simpler version without it is equally acceptable at this stage — just type the numbers you found.

**6.10** Check it.

```bash
cat results/summary.txt
```
```
Variant Summary - Skill India 2026
Total samples: 251
Alpha samples: 38
Indian samples: 48
```

**6.11** Conditional final step.

```bash
ls results/summary.txt && echo "Analysis complete"
```

If the file does not exist, `ls` fails and the message is not printed. This is the pattern you want for any step that should only run when the previous one worked.

---

## Stretch goal solutions

**S1** Clade frequencies in the UK file.

```bash
tail -n +2 coronavirus/variants/uk_variants.csv | cut -d',' -f2 | sort | uniq -c | sort -rn
```

```
     31 20I (Alpha; V1)
     15 21J (Delta)
      1 21I (Delta)
      1 21A (Delta)
```

`tail -n +2` starts from line 2, skipping the header; `cut -d',' -f2` takes the clade column; `sort` groups identical values; `uniq -c` counts them; `sort -rn` ranks by count.

Notice how different this is from India, where 20A dominated and Delta did not appear at all. The same three-line pipeline, pointed at a different file, tells a completely different epidemiological story.

**S2** Total sequencing samples.

```bash
ls sequencing/run1/ | wc -l     # 8 files
ls sequencing/run2/ | wc -l     # 4 files
```

12 files in total, but each sample is a **pair** (`_1` and `_2`), so that is **6 samples**: A, B, C, D in run1 and E, F in run2. Counting the forward reads only gives the answer directly:

```bash
ls sequencing/run*/*_1.fq.gz | wc -l
```
```
6
```

This matches `sample_metadata.csv`, which lists six samples.

**S3** Total hospital record lines.

```bash
wc -l hospital_records/*.tsv | tail -1
```
```
 1090143 total
```

Each of the 147 files has one header line, so the number of actual data rows is 1090143 − 147 = **1,089,996**.

**S4** Largest file versus most sequences.

```bash
ls -S coronavirus/sequences/        # sorted by size, largest first
grep -c "^>" coronavirus/sequences/*.fa
```

`switzerland_sequences.fa` is both the largest on disk and has the most sequences at 59. **Yes, the same country** — but that is not guaranteed in general, since sequence lengths differ. A file could hold fewer, longer sequences and still be bigger. Always check which question you are actually answering: file size and record count are not the same measurement.

---

## Common mistakes seen in this session

| Mistake | What happens | Fix |
|---------|--------------|-----|
| `>` instead of `>>` | Silently overwrites the file | Use `>>` to add to a file |
| Forgetting the header row | Counts are off by one per file | Check with `head -1` |
| `cat` on a large FASTA | Terminal floods with sequence | `head`, `tail` or `less` |
| Plain `sort` on numbers | 12 sorts before 9 | Use `sort -n` |
| `cp` on a directory without `-r` | "omitting directory" error | Add `-r` |
| `grep "IN"` without `^` | Matches "IN" anywhere in the line | Anchor with `^` |
| Running `rm` before `ls` | Deletes the wrong files, permanently | Always preview the pattern first |
| Wrong working directory | "No such file or directory" | Run `pwd` before blaming the command |
