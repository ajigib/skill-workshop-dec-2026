#!/usr/bin/env bash
# Skill India 2026 - Day 2: Linux Fundamentals
# Extracts the practice dataset and checks the environment.

set -e

echo "=========================================="
echo " Day 2 - Linux Fundamentals: setup"
echo "=========================================="
echo

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

# 1. Extract the dataset
if [ -d "data/data-shell" ]; then
    echo "[1/3] Dataset already extracted at data/data-shell - skipping."
else
    echo "[1/3] Extracting the practice dataset..."
    tar -xzf data/data-shell.tar.gz -C data/
    echo "      Done."
fi
echo

# 2. Check the dataset is complete
echo "[2/3] Checking the dataset..."
EXPECTED="data/data-shell/molecules data/data-shell/coronavirus data/data-shell/sequencing data/data-shell/hospital_records data/data-shell/my_programs"
MISSING=0
for d in $EXPECTED; do
    if [ -d "$d" ]; then
        n=$(find "$d" -type f | wc -l)
        printf "      %-40s %4s files\n" "$d" "$n"
    else
        echo "      MISSING: $d"
        MISSING=1
    fi
done
if [ "$MISSING" -eq 1 ]; then
    echo "      Some directories are missing. Re-run after deleting data/data-shell."
    exit 1
fi
echo

# 3. Report the shell
echo "[3/3] Your environment:"
echo "      Shell:     $SHELL"
echo "      Working in: $(pwd)"
echo
echo "Setup complete. Start the session with:"
echo
echo "    cd $SCRIPT_DIR/data/data-shell"
echo "    ls"
echo
