#!/usr/bin/env bash
# Checks every workshop tool runs. Use at the troubleshooting clinic:  bash check.sh
# Command names verified against what the bioconda packages actually install.
source "$HOME/miniforge3/etc/profile.d/conda.sh" 2>/dev/null || { echo "FAIL: Miniforge not installed. Run install.sh"; exit 1; }

fail=0
check() {  # name, then a command that prints a version
  local name=$1; shift
  if out=$("$@" 2>&1) && [ -n "$out" ]; then printf "  OK    %-10s %s\n" "$name" "$(echo "$out" | head -1)"
  else printf "  FAIL  %s\n" "$name"; fail=1; fi
}

if conda activate workshop 2>/dev/null; then
  echo "workshop environment:"
  check seqkit    seqkit version
  check fastqc    fastqc --version
  check fastp     fastp --version
  check multiqc   multiqc --version
  check spades    spades.py --version
  check quast     sh -c 'quast.py --version 2>&1 | grep -i quast'
  check bwa       sh -c 'bwa 2>&1 | grep Version'      # bwa has no --version flag
  check samtools  samtools --version
  check bcftools  bcftools --version
  check freebayes freebayes --version
  check amrfinder amrfinder --version
  check mafft     mafft --version
  check iqtree    iqtree --version                      # IQ-TREE 3 (also 'iqtree3'); there is no 'iqtree2'
  check kraken2   kraken2 --version
  check krona     command -v ktImportText
  conda deactivate
else
  echo "  FAIL  'workshop' environment missing. Run install.sh"; fail=1
fi

if conda activate abricate 2>/dev/null; then
  echo "abricate environment:"
  check abricate  abricate --version
  conda deactivate
else
  echo "  FAIL  'abricate' environment missing. Run install.sh"; fail=1
fi

[ $fail -eq 0 ] && echo "All tools OK." || { echo "Some tools failed. Re-run install.sh, then call an instructor."; exit 1; }
