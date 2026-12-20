# croSSRoad: Hands-on Practice

**croSSRoad** is a pipeline for comparing multiple genomes of one organism at the level of **Simple Sequence Repeats (SSRs)**. It works on linear single-chromosome genomes from prokaryotes, viruses and eukaryotes.

Tool: <https://github.com/BioinformaticsOnLine/croSSRoad> | Web GUI: <https://crossroad.igib.res.in/>

**In this exercise you will**

1. Install croSSRoad with mamba
2. Get data and understand the three input files
3. Run the three analysis modes
4. Change per-motif thresholds
5. Do a reference-relative comparison and read the outputs

---

## 1. About the tool

### What is an SSR?

An SSR (microsatellite) is a short motif repeated in tandem, for example `ATATATATATAT` is the motif `AT` repeated 6 times.

| Class | Motif length | Example |
|---|---|---|
| Mono | 1 | `AAAAAAAAAAAA` |
| Di | 2 | `ATATATATATAT` |
| Tri | 3 | `CAGCAGCAGCAG` |
| Tetra | 4 | `GATAGATAGATA` |
| Penta | 5 | `AAGTCAAGTCAAGTC` |
| Hexa | 6 | `ACGTTAACGTTA` |

croSSRoad finds SSRs with the PERF tool, then compares them across genomes.

### What it tells you

- SSR conservation across genomes
- Hotspot genes with variable SSR lengths
- Changes in SSRs over time (evolutionary trends)
- Conserved SSRs with conserved flanking regions, which can be used as molecular markers or for primer design

### Features

| Feature | What it does |
|---|---|
| SSR count | Total SSRs in each genome |
| Relative abundance and density | SSR frequency and density relative to genome size |
| Conserved, shared and unique motifs | Motifs found in all genomes, a subset, or only one |
| Conserved flanking regions | SSRs surrounded by conserved sequence (marker and primer candidates) |
| SSR location | Whether an SSR lies in a gene, at a gene boundary, or outside genes |
| SSR variation in genes | Genes carrying variable SSRs |
| Temporal variation | SSR length changes across sampling years |

---

## 2. Installation with mamba

Create a clean environment first, as recommended in the manual:

```bash
conda create -n crossroad_env
conda activate crossroad_env
conda install conda-forge::mamba
mamba install -c jitendralab -c bioconda -c conda-forge crossroad -y
```

If the solver complains, use flexible channel priority:

```bash
mamba install crossroad -c jitendralab -c bioconda -c conda-forge --channel-priority flexible -y
```

Check the installation:

```bash
crossroad -h
```

Update later with:

```bash
mamba update -c jitendralab -c bioconda -c conda-forge crossroad
```

---

## 3. Data and input files

### 3.1 Download genomes

We use Monkeypox virus (MPXV) genomes of about 197 kb, with `NC_063383.1` as the reference (the same ID the tool's GUI example uses).

```bash
mkdir crossroad_practice && cd crossroad_practice

wget -O NC_063383.1.fasta "https://eutils.ncbi.nlm.nih.gov/entrez/eutils/efetch.fcgi?db=nuccore&id=NC_063383.1&rettype=fasta&retmode=text"
wget -O ON563414.3.fasta  "https://eutils.ncbi.nlm.nih.gov/entrez/eutils/efetch.fcgi?db=nuccore&id=ON563414.3&rettype=fasta&retmode=text"
wget -O MT903340.1.fasta  "https://eutils.ncbi.nlm.nih.gov/entrez/eutils/efetch.fcgi?db=nuccore&id=MT903340.1&rettype=fasta&retmode=text"
```

I have not tested the last two accessions. If one fails, use another complete MPXV genome from NCBI Virus.

For a ready-made example, the GUI (<https://crossroad.igib.res.in/>) has a **How to Format?** button and an example dataset of 404 genomes, and the manual refers to test data shipped with the tool.

### 3.2 The three input files

croSSRoad needs these three files. Put them in one folder, for example `input_dir/`.

**a) Multi-FASTA: `all_genome.fa`**

- One file containing all genomes
- The reference genome must be included in this same file
- All genomes must be in the **same orientation** (see section 3.3)
- Each FASTA header ID must match the IDs in the other two files exactly

**b) Metadata: `genome_categories.tsv`**

Tab-separated with exactly four columns. The headers are fixed, except the third, which can be renamed (for example to `country`).

| genomeID | category | optional_category | year |
|---|---|---|---|
| EPI_IS_023 | A.1 | USA | 1994 |
| EPI_IS_024 | B.1 | USA | 2003 |
| EPI_IS_025 | A.1 | India | 2019 |

- `category` is essential and groups genomes for analysis and plots (lineage, cluster, sample type, source). With more than 15 genomes you must group them, or the plots are hard to read. With fewer than 15 you can repeat the `genomeID` in this column to view each genome separately.
- `optional_category` is descriptive only and is not used for grouping. Its name appears throughout the output.

**c) Gene annotation: `gene.bed`**

Tab-separated, no header, four columns:

| genomeID | Start | Stop | Gene name |
|---|---|---|---|
| EPI_IS_023 | 210 | 700 | OPX_2 |
| EPI_IS_023 | 1000 | 1800 | PHOI |

Sorted in ascending order, with no negative values. The manual says the start value should be bigger than the stop value, which is the reverse of the usual BED convention. Check this against the tool's sample data.

In the web GUI, only the FASTA is mandatory (at least two genomes); the metadata and BED files are optional.

### 3.3 Orientation

croSSRoad reads one strand only. If some genomes are reverse-complemented relative to the others, the same SSR appears as a different motif and comparisons become misleading. Check orientation before running. The manual suggests BLAST (using the strand column), minimap, seqkit sliding or MUMmer.

---

## 4. Run the three analysis modes

### Mode 1: Reference-free

All genomes are compared with each other, with no baseline genome.

```bash
crossroad -i input_dir -o out_reffree -p
```

| Flag | Meaning |
|---|---|
| `-i` | Input directory containing `all_genome.fa`, `genome_categories.tsv`, `gene.bed` |
| `-o` | Output directory (default `jobOut`) |
| `-p` | Generate plots |

You can also pass the files separately instead of a directory:

```bash
crossroad -fa all_genome.fa -c genome_categories.tsv -b gene.bed -o out_reffree -p
```

### Mode 2: Reference-based

SSRs are compared against one reference genome. Give the exact ID from your files:

```bash
crossroad -i input_dir -o out_ref -p -ref NC_063383.1
```

The reference must be present in all three input files like any other genome. Do not supply it separately.

### Mode 3: With flanking regions

Extracts 10 bp on both sides of every SSR. Conserved SSRs with conserved flanks are candidates for molecular markers and primer design. This step takes longer.

```bash
crossroad -i input_dir -o out_flank -p -ref NC_063383.1 -f
```

---

## 5. Per-motif thresholds

croSSRoad reports an SSR only if it has at least a minimum number of repeat units, set separately for each motif class:

| Flag | Class | Default |
|---|---|---|
| `--mono` | Mono | 12 |
| `--di` | Di | 6 |
| `--tri` | Tri | 4 |
| `--tetra` | Tetra | 3 |
| `--penta` | Penta | 3 |
| `--hexa` | Hexa | 2 |

One section of the manual lists Mono 10 and Penta 2, but `crossroad -h` and the GUI give the values above. Trust `crossroad -h`.

Higher values are stricter (fewer SSRs); lower values are more sensitive (more SSRs).

```bash
# Stricter
crossroad -i input_dir -o out_strict -p -ref NC_063383.1 --mono 15 --di 8 --tri 6 --tetra 4 --penta 4 --hexa 3

# More sensitive
crossroad -i input_dir -o out_loose -p -ref NC_063383.1 --mono 8 --di 4 --tri 3 --tetra 2 --penta 2 --hexa 2
```

You can change only some classes, for example `--mono 10 --di 5`.

### Other parameters

| Flag | Purpose | Default |
|---|---|---|
| `-l` / `-L` | Minimum / maximum genome length | 1000 / 10,000,000 |
| `-u` | Maximum N bases allowed per genome | 0 |
| `-rc` | Minimum repeat count for hotspot filtering (keeps values above this) | 1 |
| `-g` | Minimum genome count for hotspot filtering (keeps values above this) | 2 |
| `-t` | Threads | 50 |

Set `-t` to the number of cores on your machine, for example `-t 4`. If a genome is missing from the results, it may have been filtered out by length or N content, so adjust `-l`, `-L` or `-u`.

---

## 6. Reference-relative comparison

The reference flag changes what the hotspot files contain:

| Output | With `-ref` | Without `-ref` |
|---|---|---|
| `hssr_data.csv` | Only SSR variation that differs from the reference | All variation meeting the criteria |
| `mutational_hotspot.csv` | Hotspots from differences against the reference | Hotspots from all SSRs |
| `all_variations.csv` | All variations of SSRs that differ from the reference | All variations of all SSRs |
| `ref_ssr_genecombo.csv` | Created, lists SSRs differing from the reference | Not created |

Exercise: run Mode 1 and Mode 2 on the same data and compare the two hotspot files. Which genes appear only in the reference-based run, and why?

---

## 7. Understanding the output

Each run creates `<output_dir>/job_XXXX/` with a log file and three folders.

**Main** (key results)

| File | Contents |
|---|---|
| `mergedOut.tsv` | Every SSR in every genome: motif, length, position, repeat count, GC%, N count, metadata and genome length |
| `ssr_genecombo.tsv` | Only SSRs inside genes, with position within the gene |
| `hssr_data.csv` | Genes with SSR polymorphism, in detail |
| `mutational_hotspot.csv` | Hotspot genes with SSR polymorphism, concise |
| `flanks/` | Created with `-f` (see below) |

**Intermediate** (supporting files, useful for troubleshooting)

| File | Contents |
|---|---|
| `perf_params.txt` | Thresholds used in your run |
| `perf_out.tsv` | Raw PERF output |
| `filtered_genomes.fa` | Genomes that passed the quality filters |
| `genome_stats.tsv` | Genome lengths and N counts |
| `locicons.txt` | SSRs conserved across all genomes |
| `all_variations.csv` | All variation, before hotspot filtering |
| `genes_non_ssr.tsv` | Genes with no SSRs |
| `ssr_non_gene.tsv` | SSRs that fall outside genes |

**Plots** (14 subfolders, each with PNG and interactive HTML plots, the CSV used, and a statistics file)

`category_country_sankey`, `gene_country_sankey`, `ssr_conservation`, `motif_conservation`, `motif_repeat_count_by_gene`, `ssr_gene_intersection`, `ssr_gc_distribution`, `temporal_ssr_distribution`, `upset_plot`, `relative_abundance`, `relative_density`, `motif_distribution_heatmap`, `ssr_gene_genome_dot_plot`, and `reference_ssr_distribution` (reference-based runs only).

### Reading the main plots

| Plot | Shows |
|---|---|
| SSR GC distribution | SSR count per genome, coloured by GC content |
| Motif conservation | Pie chart of conserved vs unique motifs |
| SSR conservation | Like motif conservation, but by SSR length |
| UpSet plot | Motifs shared across categories |
| Relative abundance | Stacked bars of SSR counts by class per category |
| Relative density | Stacked bars of SSR length by class per category |
| Motif heatmap | Genomes (rows) vs motif counts (columns) |
| Intersection plot | Whether SSRs sit at gene start, stop or inside the gene |
| Temporal variation | SSR length change over time in hotspot genes |
| SSR dot plot | Polymorphic motifs per gene and genome; dot size shows SSR length |

### Flanking-region output

With `-f`, the `flanks` folder in Main contains:

- `pattern_summary.tsv`: conserved SSRs with their flanking sequences
- `flanked.tsv`: full coordinates (10 bp upstream, SSR, 10 bp downstream), usable for primer design

Check species-specificity of the flanks with an online BLAST search.

---

## 8. Using the web GUI

1. Open <https://crossroad.igib.res.in/> and click **Start Analysis**.
2. Upload the multi-FASTA and enter the number of genomes. Optionally add the metadata and BED files.
3. Set the configuration: reference ID (optional), flanking regions (beta), and the PERF thresholds.
4. Click **Submit Job** and **save the Job ID**, which you need to retrieve results later.
5. Use **Load Demo Analysis** to explore the example dataset.

Each plot has Stats, Fullscreen, View Data, Refresh and Download (PNG) options, and each table can be searched, filtered by column and exported as CSV.

---

## 9. Challenge questions

1. Which motif class is most abundant, and does that change under the strict and loose thresholds?
2. Which genes carry SSRs that differ from the reference?
3. How does the number of conserved SSRs change when you add another genome?
4. What happens to the hotspot results when you raise `-g` (minimum genome count)?
5. Run the same data in the GUI and compare it with your command-line result.

## 10. Troubleshooting

| Problem | Check |
|---|---|
| Reference not found | The `-ref` ID must match exactly in the FASTA, metadata and BED files |
| Genome missing from results | Length limits (`-l`, `-L`) or N content (`-u`) |
| Unexpected motif differences | Mixed genome orientation (section 3.3) |
| Slow run | Lower `-t` to your core count; the `-f` flank step is slow |
| Hard-to-read plots | More than 15 genomes need a real `category` grouping |

## Citation

If you use croSSRoad in your research, see the repository for citation details: <https://github.com/BioinformaticsOnLine/croSSRoad>
