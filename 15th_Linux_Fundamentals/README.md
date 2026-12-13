# Day 2: Linux Fundamentals

**Skill India 2026 — Hands-on Bioinformatics Training**
Tuesday, 15 December 2026 · Instructor: **Vaishnavi Lal**

Module 1, Part A. A beginner's guide to the command line, file systems and essential Unix and Linux concepts. Every command in this document is run directly in the terminal against the practice dataset supplied in this folder.

---

## Contents

| # | Section |
|---|---------|
| 0 | [Before you start](#0-before-you-start) |
| 1 | [Origins of Unix and Linux](#1-origins-of-unix-and-linux) |
| 2 | [Key terminologies](#2-key-terminologies) |
| 3 | [Why the command line](#3-why-the-command-line) |
| 4 | [Navigation commands](#4-navigation-commands) |
| 5 | [The file system and paths](#5-the-file-system-and-paths) |
| 6 | [Tab completion](#6-tab-completion) |
| 7 | [Creating directories](#7-creating-directories) |
| 8 | [Creating files](#8-creating-files) |
| 9 | [Copying and moving files](#9-copying-and-moving-files) |
| 10 | [Removing files and directories](#10-removing-files-and-directories) |
| 11 | [Wildcards](#11-wildcards) |
| 12 | [Viewing file contents](#12-viewing-file-contents) |
| 13 | [Counting with wc](#13-counting-with-wc) |
| 14 | [Output redirection](#14-output-redirection) |
| 15 | [Pipes](#15-pipes) |
| 16 | [Working with CSV data](#16-working-with-csv-data) |
| 17 | [Command chaining](#17-command-chaining) |
| 18 | [Best practices](#18-best-practices) |
| 19 | [Practice sessions](#19-practice-sessions) |
| 20 | [Command reference](#20-command-reference) |

---

## 0. Before you start

### Set up the dataset

From inside this folder, run the setup script once:

```bash
bash setup.sh
```

This extracts the practice dataset into `data/data-shell/` and checks that everything arrived. Then move into the dataset, which is where you will work for the whole day:

```bash
cd data/data-shell
```

### What is in the dataset

```
data-shell/
├── README.txt                  Description of the dataset
├── things.txt                  A short reading list
├── coronavirus/
│   ├── proteins.fa.gz          Compressed protein sequences
│   ├── sequences/              5 FASTA files, one per country
│   └── variants/               5 CSV files, variant classification per sample
├── molecules/                  6 molecule structures in PDB format
├── sequencing/
│   ├── sample_metadata.csv     Sample to condition mapping
│   ├── run1/                   8 compressed FASTQ files (4 samples, paired)
│   └── run2/                   4 compressed FASTQ files (2 samples, paired)
├── hospital_records/           147 TSV files of simulated A&E records
└── my_programs/                3 small shell scripts
```

> **Note on the dataset README:** `README.txt` refers to a directory called `covid19`. In this copy it is named `coronavirus`. Everything else matches.

### A note for macOS users

macOS Terminal uses **zsh** by default; the workshop Linux machines use **bash**. Almost everything today is identical, but if a command behaves unexpectedly on your Mac, check which shell you are in with `echo $SHELL`.

### Case sensitivity

Unix is case sensitive. `README.txt`, `readme.txt` and `Readme.TXT` are three different files. This catches everybody at least once.

---

## 1. Origins of Unix and Linux

| Era | Event |
|-----|-------|
| 1970s | Unix created at Bell Labs by Ken Thompson and Dennis Ritchie |
| 1991 | Linux kernel released by Linus Torvalds as open source |
| Today | Powers smartphones, supercomputers and cloud infrastructure |

Why this matters to you: nearly every bioinformatics tool is written for Unix-like systems. Learning the conventions once means every new tool you meet feels familiar.

---

## 2. Key terminologies

| Term | What it is |
|------|------------|
| **Unix** | A family of multitasking, multi-user operating systems, including Linux and macOS |
| **Terminal** | The application where you type commands, such as GNOME Terminal or iTerm2 |
| **Shell** | The program that interprets your commands; it sits between you and the operating system |
| **Bash** | Bourne Again SHell, the most common shell and the default on most Linux systems |

The terminal is the *window*. The shell is the *program running inside it*. People use the words interchangeably, but knowing the difference helps when reading error messages.

---

## 3. Why the command line

Graphical interfaces are fine for simple tasks. The command line becomes essential when you need to:

- Process thousands of files in seconds.
- Automate repetitive tasks with scripts.
- Work on remote servers and HPC clusters, which usually have no graphical interface at all.
- Build reproducible bioinformatics pipelines, where every step is written down and can be run again.

**A concrete example from today's dataset.** The `hospital_records/` folder holds 147 files. Counting the lines in all of them by hand is a day's work. On the command line it is one command that finishes instantly:

```bash
wc -l hospital_records/*.tsv | tail -1
```

```
 1090143 total
```

Over a million rows, counted in under a second.

---

## 4. Navigation commands

### Syntax of a command

Every command follows the same shape:

```
command  [options]  [arguments]
   ls       -l       Documents
```

- **command** — what to run
- **options** — flags that change the behaviour, usually starting with `-`
- **arguments** — what to run it on

### The commands

| Command | Description |
|---------|-------------|
| `pwd` | Print current working directory |
| `ls` | List files and directories |
| `ls -l` | Detailed, long listing |
| `ls -a` | Show all files, including hidden ones |
| `ls -la` | Long listing including hidden files |
| `ls -lh` | Long listing with human-readable file sizes |
| `cd <dir>` | Change to a directory |
| `cd ..` | Go up one level |
| `cd ~` | Go to your home directory |
| `cd /` | Go to the root directory |
| `cd -` | Go back to the previous directory |

### Try it

```bash
# Where am I?
pwd

# What's here?
ls

# More detail, with readable sizes
ls -lh

# Show hidden files too
ls -la

# Go into a directory and look around
cd molecules
ls
pwd

# Come back up
cd ..
pwd
```

Expected output from `ls` inside `data-shell`:

```
coronavirus  hospital_records  molecules  my_programs  README.txt  sequencing  things.txt
```

> The exact ordering can differ between systems, because `ls` sorts according to your locale settings. Some machines list `README.txt` first. The set of seven names is what matters.

### Getting help

```bash
ls --help        # quick inline help
man ls           # full manual, press q to quit
```

---

## 5. The file system and paths

The file system is a tree. Everything hangs off the root, written `/`.

```
/
├── home/
│   └── ubuntu/
│       ├── Documents/
│       └── Downloads/
├── etc/
└── usr/
```

### Absolute versus relative paths

| Type | Starts from | Example |
|------|-------------|---------|
| **Absolute** | The root, `/` | `/home/ubuntu/data-shell/molecules/ethane.pdb` |
| **Relative** | Where you are standing now | `molecules/ethane.pdb` |

An absolute path always points to the same place. A relative path depends on your current directory, which is why `pwd` matters.

### Special shortcuts

| Symbol | Meaning |
|--------|---------|
| `~` | Your home directory |
| `..` | Parent directory, one level up |
| `.` | Current directory |

### Try it

```bash
# These two do the same thing when you are in data-shell
ls molecules
ls ./molecules

# Go up one level and look back down
cd ..
ls data-shell/molecules
cd data-shell

# Jump home and back
cd ~
pwd
cd -
```

---

## 6. Tab completion

Press **Tab** while typing and the shell completes the name for you.

- One match → it completes automatically.
- Several matches → press Tab twice to list them all.

### Try it

```bash
# Type this, then press Tab:
ls mol

# It becomes:
ls molecules/

# Now type 'e' and press Tab:
ls molecules/e      ->   ls molecules/ethane.pdb

# Type 'c' and press Tab twice to see both matches starting with c:
ls co      ->   coronavirus/
```

> **Make this a habit from the first hour.** It prevents the single most common error, the mistyped filename, and it confirms a file exists before you run anything against it.

---

## 7. Creating directories

| Command | Description |
|---------|-------------|
| `mkdir <dir>` | Create a new directory |
| `mkdir -p <path>` | Create a directory and any missing parent directories |

### Try it

```bash
# Create a working directory for today
mkdir -p ~/skillindia_day2
cd ~/skillindia_day2
pwd

# Create a subdirectory
mkdir results
ls

# Create nested directories in one command
mkdir -p project/data/raw
ls -R project
```

Without `-p`, `mkdir project/data/raw` fails because `project` and `project/data` do not exist yet. With `-p` the whole chain is created at once.

---

## 8. Creating files

| Command | Description |
|---------|-------------|
| `touch <file>` | Create an empty file, or update its timestamp |
| `echo "text" > file` | Write text to a file |
| `echo "text" >> file` | Append text to a file |
| `cat > file << 'EOF'` | Write a multi-line file using a heredoc |

### Try it

```bash
cd ~/skillindia_day2

# Create several empty files at once
touch notes.txt results.txt log.txt
ls

# Write content to a file
echo "Day 2: Linux Fundamentals" > notes.txt
cat notes.txt

# Append a second line (note the double >>)
echo "Instructor: Vaishnavi Lal" >> notes.txt
cat notes.txt
```

```
Day 2: Linux Fundamentals
Instructor: Vaishnavi Lal
```

Writing a multi-line file with a heredoc:

```bash
cat > plan.txt << 'EOF'
Morning:   navigation, paths, creating files
Afternoon: wildcards, redirection, pipes
Evening:   practice exercises
EOF

cat plan.txt
```

---

## 9. Copying and moving files

| Command | Description |
|---------|-------------|
| `cp <src> <dest>` | Copy a file |
| `cp -r <src> <dest>` | Copy a directory and everything inside it |
| `mv <old> <new>` | Move a file, or rename it |

`mv` does double duty: moving and renaming are the same operation to Unix.

### Try it

```bash
cd ~/skillindia_day2

# Copy a single file to a backup name
cp notes.txt notes_backup.txt
ls

# Copy an entire directory
cp -r project project_backup
ls

# Rename a file
mv notes_backup.txt notes_15dec.txt
ls

# Move a file into a directory
mv notes_15dec.txt results/
ls results
```

---

## 10. Removing files and directories

| Command | Description |
|---------|-------------|
| `rm <file>` | Remove a file |
| `rm -i <file>` | Remove with a confirmation prompt |
| `rm -r <dir>` | Remove a directory and all its contents |
| `rm -r -i <dir>` | Recursive removal, asking before each item |
| `rmdir <dir>` | Remove a directory only if it is empty |

> ### WARNING
> **The Unix shell has no recycle bin.** A deleted file is gone immediately. There is no undo.
>
> Build these habits now:
> 1. **Preview first.** Run `ls` on the pattern before you run `rm` on it.
> 2. **Use `-i`** when working with anything you cannot recreate.
> 3. **Never run `rm -rf /`** or anything resembling it.

### Try it

```bash
cd ~/skillindia_day2

# ALWAYS preview what a pattern matches first
ls *.txt

# Then delete, with confirmation
rm -i log.txt

# Remove a directory and its contents
rm -r project_backup
ls
```

---

## 11. Wildcards

Wildcards let one command act on many files. The shell expands the pattern **before** the command runs.

### `*` matches zero or more characters

| Pattern | Matches |
|---------|---------|
| `*.pdb` | All files ending in `.pdb` |
| `p*.pdb` | Files starting with `p` and ending in `.pdb` |
| `*india*` | Any name containing `india` |

### `?` matches exactly one character

| Pattern | Matches |
|---------|---------|
| `?ethane.pdb` | `methane.pdb` |
| `???ane.pdb` | `cubane.pdb`, `ethane.pdb`, `octane.pdb` |
| `sample?_1.fq.gz` | `sampleA_1.fq.gz`, `sampleB_1.fq.gz`, and so on |

### Try it

```bash
cd ~/skillindia_day2/../   # or wherever your data-shell is
cd data-shell

# All PDB files
ls molecules/*.pdb
```

```
molecules/cubane.pdb   molecules/methane.pdb  molecules/pentane.pdb
molecules/ethane.pdb   molecules/octane.pdb   molecules/propane.pdb
```

```bash
# Only those starting with 'p'
ls molecules/p*.pdb
```

```
molecules/pentane.pdb  molecules/propane.pdb
```

```bash
# Exactly three characters before 'ane.pdb'
ls molecules/???ane.pdb
```

```
molecules/cubane.pdb  molecules/ethane.pdb  molecules/octane.pdb
```

```bash
# All forward reads across both sequencing runs
ls sequencing/run*/*_1.fq.gz
```

```
sequencing/run1/sampleA_1.fq.gz  sequencing/run1/sampleD_1.fq.gz
sequencing/run1/sampleB_1.fq.gz  sequencing/run2/sampleE_1.fq.gz
sequencing/run1/sampleC_1.fq.gz  sequencing/run2/sampleF_1.fq.gz
```

```bash
# All hospital records from 2005
ls hospital_records/*2005*
```

> **Why `???ane.pdb` does not match `methane.pdb`:** `methane` has four characters before `ane`, not three. `pentane` and `propane` also have four. Count carefully.

---

## 12. Viewing file contents

| Command | Description |
|---------|-------------|
| `cat <file>` | Print the entire file |
| `head <file>` | First 10 lines |
| `head -n N <file>` | First N lines |
| `tail <file>` | Last 10 lines |
| `tail -n N <file>` | Last N lines |
| `less <file>` | Paginated viewer; arrow keys to scroll, `q` to quit |
| `grep <pattern> <file>` | Print lines matching a pattern |
| `zcat <file.gz>` | Print a compressed file without unzipping it |

### Try it

```bash
# A short file - cat is fine
cat molecules/methane.pdb
```

```
COMPND      METHANE
AUTHOR      DAVE WOODCOCK  95 12 18
ATOM      1  C           1       0.257  -0.363   0.000  1.00  0.00
ATOM      2  H           1       0.257   0.727   0.000  1.00  0.00
ATOM      3  H           1       0.771  -0.727   0.890  1.00  0.00
ATOM      4  H           1       0.771  -0.727  -0.890  1.00  0.00
ATOM      5  H           1      -0.771  -0.727   0.000  1.00  0.00
TER       6              1
END
```

```bash
# A large file - NEVER cat this one, it is 1.4 MB of sequence
head -n 2 coronavirus/sequences/india_sequences.fa
```

```
>IN01/ARTIC/medaka MN908947.3
ATTAAAGGTTTATACCTTCCCAGGTAACAAACCAACCAACTTTCGATCTCTTGTAGATCTGTTCTCTAAACGAACTTTAAAATCTGTGTGGCTGTCACTCGGCTGCATGCTTAGTGCACTCACGCAGTATAATTAATAACTAATTACTGTCGTTGACAGGACACGAGTAACTCGTCTATCTTCTGCAGGCTGCTTACGGTTTCGTCCGTGTTGCAGCCGATCATCAGCACATCTAGGTTT
```

```bash
# The last few samples in a variants file
tail -n 3 coronavirus/variants/india_variants.csv
```

```bash
# Search for a pattern
grep "Alpha" coronavirus/variants/india_variants.csv
```

```bash
# Interactive viewer - best for anything large
less coronavirus/sequences/india_sequences.fa
# press q to quit
```

```bash
# Peek inside a compressed file without unzipping it
zcat sequencing/run1/sampleA_1.fq.gz | head -4
```

> **Rule of thumb:** use `head` or `less` on anything you have not seen before. `cat` on a 1.4 MB FASTA file will flood your terminal with sequence and you will have to scroll back for a long time.

---

## 13. Counting with wc

`wc` is short for **word count**. Its output is, in order: **lines, words, characters, filename**.

| Option | Description |
|--------|-------------|
| `wc <file>` | Lines, words and characters |
| `wc -l` | Lines only |
| `wc -w` | Words only |
| `wc -c` | Characters, that is bytes, only |

### Try it

```bash
# Full count
wc molecules/methane.pdb
```

```
  9  69 422 molecules/methane.pdb
```

```bash
# Lines only
wc -l molecules/methane.pdb
```

```
9 molecules/methane.pdb
```

```bash
# Across several files at once - note the total line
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

```bash
# How many samples are in the India variants file?
wc -l coronavirus/variants/india_variants.csv
```

```
49 coronavirus/variants/india_variants.csv
```

> **Careful:** that is 49 *lines*, but only **48 samples** — the first line is the column header. Always check whether your file has a header before reporting a count.

---

## 14. Output redirection

By default, output goes to your screen. Redirection sends it to a file instead.

| Operator | Description |
|----------|-------------|
| `>` | Write output to a file, **overwriting** anything already there |
| `>>` | **Append** output to the end of a file |
| `<` | Read input from a file |

### Try it

```bash
cd ~/skillindia_day2

# Save a listing to a file
ls ~/skillindia_day2/../data-shell/molecules > molecule_list.txt
cat molecule_list.txt

# Save line counts to a file
wc -l ../data-shell/molecules/*.pdb > counts.txt
cat counts.txt

# Append more counts to the SAME file - nothing is lost
wc -l ../data-shell/coronavirus/variants/*.csv >> counts.txt
cat counts.txt
```

> **The classic mistake:** using `>` when you meant `>>`. A single `>` silently wipes the file. If you have just spent ten minutes building a results file, that hurts. When in doubt, use `>>`.

---

## 15. Pipes

The pipe, `|`, feeds the output of one command straight into the next, with no file in between.

```
command1 | command2 | command3
```

This is the heart of the Unix philosophy: **small tools that each do one thing well, chained together into powerful pipelines.**

### Try it

```bash
cd data-shell

# How many PDB files are there?
ls molecules/*.pdb | wc -l
```

```
6
```

```bash
# Sort the molecule files by line count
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

```bash
# The most common pattern of all: grep piped into wc
grep "Alpha" coronavirus/variants/india_variants.csv | wc -l
```

```
7
```

```bash
# How many sequences are in the India FASTA file?
# Each sequence starts with a '>' header line
grep "^>" coronavirus/sequences/india_sequences.fa | wc -l
```

```
48
```

```bash
# Three stages: list, filter, count
ls hospital_records/ | grep "2005" | wc -l
```

```
7
```

### Reading a pipeline

Read it left to right, as a sentence. This:

```bash
grep "^>" coronavirus/sequences/india_sequences.fa | wc -l
```

says: *find the header lines, then count them.* Each stage is simple on its own, and you can always test a pipeline by building it one stage at a time and looking at the output before adding the next `|`.

---

## 16. Working with CSV data

A typical bioinformatics workflow is: **create, combine, filter, count, save.** The variants files are ideal for practising this.

### Look at the data first

```bash
head -5 coronavirus/variants/india_variants.csv
```

```
Sample,clade
IN01,20I (Alpha; V1)
IN02,20A
IN03,20I (Alpha; V1)
IN04,20A
```

Two columns: a sample identifier, and the clade that sample was assigned to.

### Combine, filter and count

```bash
# Combine all five countries into one file
cat coronavirus/variants/*.csv > all_variants.csv
wc -l all_variants.csv
```

```
256 all_variants.csv
```

```bash
# Filter for the Alpha variant
grep "Alpha" all_variants.csv | head -3
```

```bash
# Count Alpha samples across all countries
grep "Alpha" all_variants.csv | wc -l
```

```
38
```

```bash
# Save the Alpha samples to their own file
grep "Alpha" all_variants.csv > alpha_samples.csv
wc -l alpha_samples.csv
```

### Count every clade at once

```bash
tail -n +2 coronavirus/variants/india_variants.csv | cut -d',' -f2 | sort | uniq -c | sort -rn
```

```
     30 20A
      8 20B
      7 20I (Alpha; V1)
      2 19B
      1 20E (EU1)
```

Stage by stage:

| Stage | What it does |
|-------|--------------|
| `tail -n +2` | Skip the header line, start from line 2 |
| `cut -d',' -f2` | Take the second comma-separated field, the clade |
| `sort` | Put identical clades next to each other |
| `uniq -c` | Collapse duplicates and count them |
| `sort -rn` | Sort by count, highest first |

> `cut`, `sort` and `uniq` are covered in full on Day 3. Here they are just to show what a pipeline can do once you have the idea.

---

## 17. Command chaining

| Operator | Behaviour |
|----------|-----------|
| `;` | Run the next command **regardless** of whether the previous one succeeded |
| `&&` | Run the next command **only if** the previous one succeeded |
| `\|\|` | Run the next command **only if** the previous one failed |

### Try it

```bash
# Semicolon: always runs both
mkdir -p test_chain ; cd test_chain ; pwd

# && : stops if any step fails
cd ~/skillindia_day2 && mkdir -p analysis && echo "Directory ready"

# || : error handling
ls missing_directory || echo "That directory does not exist"
```

### Why `&&` matters

Compare these two:

```bash
cd results ; rm *.txt        # DANGEROUS
cd results && rm *.txt       # SAFE
```

If `cd results` fails because the directory does not exist, the first version carries on and deletes every `.txt` file **in your current directory instead**. The second version stops. Use `&&` whenever the second command only makes sense if the first one worked.

---

## 18. Best practices

### Getting help

```bash
man <command>          # full manual pages
<command> --help       # quick inline help
<command> -h           # short help, where supported
```

### File and directory habits

**Use descriptive names.**

| Poor | Better |
|------|--------|
| `data.txt` | `india_variants_2021.csv` |
| `results` | `alpha_samples_filtered` |
| `new_new_final2` | `analysis_v3_20261215` |

Avoid spaces in filenames. `my file.txt` has to be quoted everywhere; `my_file.txt` never does.

**Organise projects consistently.**

```
project/
├── data/        raw data, never edited
├── results/     everything your analysis produces
├── scripts/     the code that turns data into results
└── README.txt   what this project is and how to run it
```

Keeping `data/` read-only is the single most useful convention in this list: if a script goes wrong, you can always start again.

**Back up before editing.**

```bash
cp important_results.csv important_results.csv.bak
```

### Safety with rm

```bash
# 1. Preview what the pattern matches
ls *.tmp

# 2. Only then delete, interactively
rm -i *.tmp
```

### Scripting and reproducibility

- Comment your scripts, explaining each step.
- Use version control. This repository is itself a Git repository:

```bash
git status
git add .
git commit -m "Add Day 2 exercise results"
```

---

## 19. Practice sessions

Six hands-on sessions are in [`exercises/README.md`](exercises/README.md), working up from navigation to a full pipeline. Worked solutions, with explanations, are in [`exercises/solutions.md`](exercises/solutions.md).

| Session | Topic | Skills used |
|---------|-------|-------------|
| 1 | Finding your way around | `pwd`, `ls`, `cd`, paths |
| 2 | Building a project | `mkdir`, `touch`, `echo`, `cp`, `mv` |
| 3 | Wildcard practice | `*`, `?`, `ls` |
| 4 | Reading files safely | `head`, `tail`, `less`, `grep`, `wc` |
| 5 | Redirection and pipes | `>`, `>>`, `\|` |
| 6 | Challenge: a full mini-pipeline | Everything above |

Work through them in order. Each session states what you should see, so you can check yourself as you go.

---

## 20. Command reference

### Navigation

```bash
pwd                    # print working directory
ls                     # list files
ls -l                  # long format
ls -a                  # include hidden files
ls -lh                 # long format, human-readable sizes
cd <dir>               # change directory
cd ..                  # up one level
cd ~                   # home directory
cd -                   # previous directory
```

### File management

```bash
mkdir <dir>            # create directory
mkdir -p <path>        # create nested directories
touch <file>           # create empty file
cp <src> <dest>        # copy file
cp -r <src> <dest>     # copy directory
mv <old> <new>         # move or rename
rm <file>              # delete file
rm -i <file>           # delete with confirmation
rm -r <dir>            # delete directory
rmdir <dir>            # delete empty directory
```

### Viewing and searching

```bash
cat <file>             # print whole file
head -n N <file>       # first N lines
tail -n N <file>       # last N lines
tail -n +2 <file>      # everything from line 2 onwards
less <file>            # paginated viewer (q to quit)
zcat <file.gz>         # print a compressed file
grep <pattern> <file>  # lines matching a pattern
grep -c <pattern>      # count matching lines
grep -v <pattern>      # lines NOT matching
grep -i <pattern>      # case-insensitive
wc -l <file>           # count lines
```

### Wildcards

```bash
*.pdb                  # all .pdb files
p*.pdb                 # starting with p, ending .pdb
???ane.pdb             # exactly 3 characters before 'ane.pdb'
run*/*_1.fq.gz         # forward reads in every run directory
```

### Redirection, pipes and chaining

```bash
command > file         # write to file (overwrites)
command >> file        # append to file
command1 | command2    # pipe output into the next command
cmd1 ; cmd2            # run both regardless
cmd1 && cmd2           # run cmd2 only if cmd1 succeeded
cmd1 || cmd2           # run cmd2 only if cmd1 failed
```

### Help

```bash
man <command>
<command> --help
```

A printable one-page version is in [`cheatsheet.md`](cheatsheet.md).

---

## What comes next

| Day | Topic |
|-----|-------|
| Day 3, 16 Dec | Core Unix utilities: `grep`, `awk`, `sed`, `cut`, `paste`, `sort`, `uniq`, `comm` |
| Day 4, 17 Dec | Conda environments, seqkit and seqtk, BASH scripting |

Today's skills are the foundation for all of them. If anything here is still unclear, raise it before Day 3 rather than after.
