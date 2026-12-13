# Linux Command Cheat Sheet

**Skill India 2026 — Day 2, Linux Fundamentals**
Print this page and keep it beside you for the rest of the workshop.

---

## Where am I, what is here

| Command | Does |
|---------|------|
| `pwd` | Print working directory |
| `ls` | List files |
| `ls -l` | Long format |
| `ls -a` | Include hidden files |
| `ls -lh` | Long format, readable sizes |
| `ls -S` | Sort by size, largest first |
| `ls -R` | List subdirectories recursively |

## Moving around

| Command | Does |
|---------|------|
| `cd <dir>` | Enter a directory |
| `cd ..` | Up one level |
| `cd ~` | Home directory |
| `cd -` | Previous directory |
| `cd /` | Root directory |

| Symbol | Means |
|--------|-------|
| `~` | Home |
| `..` | Parent |
| `.` | Current directory |
| `/` | Root (at the start) or separator |

## Creating

| Command | Does |
|---------|------|
| `mkdir <dir>` | New directory |
| `mkdir -p a/b/c` | New nested directories |
| `mkdir -p p/{data,results,scripts}` | Several at once |
| `touch <file>` | Empty file |
| `echo "text" > f` | Write text to a file |
| `echo "text" >> f` | Append text to a file |

## Copying, moving, deleting

| Command | Does |
|---------|------|
| `cp a b` | Copy file |
| `cp -r a b` | Copy directory |
| `mv a b` | Move or rename |
| `rm f` | Delete file |
| `rm -i f` | Delete, asking first |
| `rm -r d` | Delete directory and contents |
| `rmdir d` | Delete empty directory only |

> **No recycle bin.** `ls` the pattern before you `rm` it.

## Looking inside files

| Command | Does |
|---------|------|
| `cat f` | Whole file |
| `head f` | First 10 lines |
| `head -n 3 f` | First 3 lines |
| `tail f` | Last 10 lines |
| `tail -n 3 f` | Last 3 lines |
| `tail -n +2 f` | From line 2 onwards |
| `less f` | Paginated viewer, `q` quits |
| `zcat f.gz` | Print a compressed file |

## Searching and counting

| Command | Does |
|---------|------|
| `grep "x" f` | Lines containing x |
| `grep -c "x" f` | Count matching lines |
| `grep -v "x" f` | Lines **not** containing x |
| `grep -i "x" f` | Ignore case |
| `grep -n "x" f` | Show line numbers |
| `grep "^x" f` | Lines **starting** with x |
| `wc f` | Lines, words, characters |
| `wc -l f` | Lines only |
| `wc -w f` | Words only |
| `wc -c f` | Bytes only |

## Wildcards

| Pattern | Matches |
|---------|---------|
| `*` | Zero or more characters |
| `?` | Exactly one character |
| `*.pdb` | All `.pdb` files |
| `p*.pdb` | Starts with p, ends `.pdb` |
| `???ane.pdb` | 3 characters, then `ane.pdb` |
| `run*/*_1.fq.gz` | Forward reads in every run directory |
| `*2005*` | Any name containing 2005 |

## Redirection, pipes, chaining

| Operator | Does |
|----------|------|
| `>` | Write to file, **overwrites** |
| `>>` | Append to file |
| `<` | Read input from file |
| `\|` | Send output into the next command |
| `;` | Run both, whatever happens |
| `&&` | Run the second only if the first succeeded |
| `\|\|` | Run the second only if the first failed |

## Patterns worth memorising

```bash
ls *.pdb | wc -l                      # count files matching a pattern
grep "^>" seqs.fa | wc -l             # count sequences in a FASTA file
grep -c "Alpha" variants.csv          # count matching lines directly
wc -l *.pdb | sort -n                 # files ranked by line count
ls dir/ | grep "2005" | wc -l         # list, filter, count
cat *.csv > combined.csv              # combine many files into one
grep -v "^Sample" combined.csv        # strip repeated header lines
cd results && rm *.tmp                # only delete if the cd worked
```

## When something goes wrong

| Symptom | Do this |
|---------|---------|
| "No such file or directory" | `pwd` — you are probably elsewhere |
| Terminal flooded with text | `Ctrl+C` |
| Stuck in `less` | `q` |
| Stuck at a `>` prompt | `Ctrl+C`; you left a quote open |
| Command not found | Check spelling and that the tool is installed |
| Pattern matched nothing | `ls` the pattern on its own first |
| Need the manual | `man <command>` or `<command> --help` |

## Keyboard shortcuts

| Keys | Does |
|------|------|
| `Tab` | Complete a filename |
| `Tab` `Tab` | List all matches |
| `Up` / `Down` | Previous commands |
| `Ctrl+C` | Stop the running command |
| `Ctrl+L` | Clear the screen |
| `Ctrl+A` | Jump to start of line |
| `Ctrl+E` | Jump to end of line |
| `Ctrl+R` | Search your command history |
