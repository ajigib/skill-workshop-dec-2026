# Day 2: Practice Sessions

**Skill India 2026 — Linux Fundamentals**
Instructor: Vaishnavi Lal

Six sessions, working up from navigation to a complete mini-pipeline. Work through them in order.

**Before you start**, make sure the dataset is extracted and you are inside it:

```bash
cd ../data/data-shell
pwd
```

Every exercise assumes you are in `data-shell` unless it says otherwise. If you get lost, run `pwd` and `cd` back.

Solutions with explanations: [`solutions.md`](solutions.md). Try each task yourself first — getting an error and working out why is the part that teaches you.

---

## Session 1 — Finding your way around

**Skills:** `pwd`, `ls`, `cd`, absolute and relative paths

| # | Task |
|---|------|
| 1.1 | Print your current working directory. |
| 1.2 | List everything in `data-shell`, including hidden files. |
| 1.3 | List the contents of `molecules/` in long format with readable file sizes. |
| 1.4 | How many files are in `hospital_records/`? (Use `ls` and `wc`.) |
| 1.5 | Move into `coronavirus/sequences/`, confirm where you are, then return to `data-shell` in a single command. |
| 1.6 | From `data-shell`, list the contents of `sequencing/run2/` **without** changing directory. |
| 1.7 | Read `README.txt` and name the three sub-directories it describes. One of them has been renamed in this copy — which one, and what is it called now? |

**You should find:** 147 files in `hospital_records/`, and the renamed directory is `covid19`, now called `coronavirus`.

---

## Session 2 — Building a project

**Skills:** `mkdir`, `touch`, `echo`, `cat`, `cp`, `mv`, `rm`

Build a tidy project directory in your home folder. Do not work inside `data-shell` for this session — treat the dataset as read-only.

| # | Task |
|---|------|
| 2.1 | Create `~/day2_project` with three subdirectories — `data`, `results`, `scripts` — using a single command. |
| 2.2 | Move into the project and confirm the structure with `ls -R`. |
| 2.3 | Create an empty file `scripts/analysis.sh`. |
| 2.4 | Write the line `Skill India 2026 - Day 2` into `README.txt` in the project root. |
| 2.5 | Append a second line with your own name to the same file, then print it to check both lines are there. |
| 2.6 | Using a heredoc, create `notes.txt` with three lines describing what you learned this morning. |
| 2.7 | Copy `README.txt` to `README_backup.txt`. |
| 2.8 | Rename `README_backup.txt` to `README_15dec.txt`. |
| 2.9 | Move `README_15dec.txt` into the `results` directory. |
| 2.10 | Copy the whole `molecules/` directory from `data-shell` into your project's `data/` directory. |
| 2.11 | Preview, then safely delete, `notes.txt`. |

**Checkpoint:** `ls -R ~/day2_project` should show `data/molecules/` with 6 PDB files, `results/README_15dec.txt`, `scripts/analysis.sh` and `README.txt`.

---

## Session 3 — Wildcard practice

**Skills:** `*`, `?`, pattern matching

Back in `data-shell` for this session.

| # | Task | How many files? |
|---|------|-----------------|
| 3.1 | List all PDB files in `molecules/`. | |
| 3.2 | List only the PDB files starting with `p`. | |
| 3.3 | List the PDB files with exactly **three** characters before `ane.pdb`. | |
| 3.4 | Write a pattern that matches `methane.pdb` **and** `pentane.pdb` but not `ethane.pdb`. | |
| 3.5 | List all FASTA files in `coronavirus/sequences/`. | |
| 3.6 | List every **forward** read (`_1`) across both sequencing runs in one command. | |
| 3.7 | List every **reverse** read (`_2`) in `run1` only. | |
| 3.8 | List all hospital records from the year 2005. | |
| 3.9 | List all hospital records from region `Y56`, any year. | |
| 3.10 | Count how many hospital record files exist for 2010. | |

**Hint for 3.4:** think about how many characters come before `ane` in each name, and whether `?` or `*` is the right tool.

---

## Session 4 — Reading files safely

**Skills:** `cat`, `head`, `tail`, `less`, `grep`, `wc`, `zcat`

| # | Task |
|---|------|
| 4.1 | Print the whole of `molecules/methane.pdb`. How many lines does it have? |
| 4.2 | Show the first 2 lines of `coronavirus/sequences/india_sequences.fa`. Why should you not use `cat` here? |
| 4.3 | Show the last 3 lines of `coronavirus/variants/uk_variants.csv`. |
| 4.4 | Open `coronavirus/sequences/switzerland_sequences.fa` in `less` and quit again. |
| 4.5 | Count the lines in every PDB file at once. Which molecule file is longest? |
| 4.6 | How many lines are in `coronavirus/variants/india_variants.csv`? How many **samples** is that? |
| 4.7 | Find every line containing `Alpha` in the India variants file. |
| 4.8 | Count the Alpha lines using a `grep` option rather than a pipe. |
| 4.9 | Show the first 4 lines of the compressed file `sequencing/run1/sampleA_1.fq.gz` without unzipping it. |
| 4.10 | Print the first line of `sequencing/sample_metadata.csv`. Which samples are in the `treated` condition? |

**You should find:** `octane.pdb` is longest at 30 lines; the India file has 49 lines but 48 samples.

---

## Session 5 — Redirection and pipes

**Skills:** `>`, `>>`, `|`

Create a working directory for your outputs first:

```bash
mkdir -p ~/day2_output
```

| # | Task |
|---|------|
| 5.1 | Save a long listing of `molecules/` to `~/day2_output/molecule_list.txt`. |
| 5.2 | Save the line counts of all PDB files to `~/day2_output/counts.txt`. |
| 5.3 | **Append** the line counts of all variant CSV files to the same `counts.txt`. Check that both sets are present. |
| 5.4 | Count how many PDB files exist, using `ls` piped into `wc`. |
| 5.5 | Count the sequences in `india_sequences.fa` by counting header lines (they start with `>`). |
| 5.6 | Do the same for all five country FASTA files, one command per country, and note which country has the most. |
| 5.7 | Count how many hospital record files are from 2005, using `ls`, `grep` and `wc` in one pipeline. |
| 5.8 | Sort the PDB files by line count, smallest first. |
| 5.9 | Combine all five variant CSV files into `~/day2_output/all_variants.csv` and count the lines. |
| 5.10 | Count how many Alpha samples there are across all five countries. |
| 5.11 | Save just the Alpha lines into `~/day2_output/alpha_samples.csv`. |

**You should find:** 6 PDB files, 48 sequences in India, 256 lines combined, 38 Alpha samples in total.

> **Watch out in 5.3:** if you use `>` instead of `>>`, you will overwrite the PDB counts and lose them. If that happens, just redo 5.2.

---

## Session 6 — Challenge: a full mini-pipeline

**Skills:** everything from today

You have been asked to produce a small summary of the coronavirus variant data. Build it step by step.

| # | Task |
|---|------|
| 6.1 | Create a project at `~/variant_summary` with `data`, `results` and `scripts` subdirectories, in one command. |
| 6.2 | Copy all five variant CSV files from `data-shell` into your project's `data/` directory. |
| 6.3 | Confirm that five files arrived and that they total 256 lines. |
| 6.4 | Combine them into `results/all_variants.csv`. |
| 6.5 | Filter out the repeated header lines so that only real sample rows remain, and save as `results/samples_only.csv`. (Hint: `grep -v`.) |
| 6.6 | How many real sample rows are there? |
| 6.7 | Extract the Alpha samples into `results/alpha.csv` and count them. |
| 6.8 | Count how many samples came from India specifically. (Hint: Indian sample IDs start with `IN`.) |
| 6.9 | Write a summary file `results/summary.txt` containing three labelled lines: total samples, Alpha samples, and Indian samples. Build it with `echo` and `>>`. |
| 6.10 | Print your summary file to check it. |
| 6.11 | Use `&&` to chain a final command that only prints "Analysis complete" if the summary file exists. |

**Expected answers:** 251 real sample rows, 38 Alpha samples, 48 Indian samples.

### Stretch goals

If you finish early:

- **S1.** Count the clades in the UK variants file and rank them by frequency, as shown in section 16 of the main README.
- **S2.** Work out how many sequencing samples there are in total across `run1` and `run2`, counting each pair of files as one sample.
- **S3.** Count the total number of lines across all 147 hospital record files. Then work out how many **data rows** that is, remembering each file has one header line.
- **S4.** Find which country FASTA file is largest on disk, and which contains the most sequences. Are they the same country?

---

## If you get stuck

| Problem | Try this |
|---------|----------|
| "No such file or directory" | Run `pwd`. You are probably not where you think you are. |
| "Permission denied" | You may be trying to write inside a read-only directory. Work in your home folder. |
| Terminal floods with text | Press `Ctrl+C` to stop it. Use `head` or `less` next time. |
| Stuck in `less` | Press `q`. |
| Stuck in a weird prompt | Press `Ctrl+C`, and check for an unclosed quote in your last command. |
| A wildcard matched nothing | Run `ls` on the pattern alone first, to see what it expands to. |
| You deleted something by accident | There is no undo. Re-extract the dataset with `bash setup.sh` after deleting `data/data-shell`. |
