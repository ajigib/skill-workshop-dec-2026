#!/usr/bin/env bash
# Skill India 2026 - Day 1: installs conda + every workshop tool.
# Runs on: WSL Ubuntu (Windows), macOS (Intel and Apple Silicon), Linux laptops.
# No sudo needed, except once on Apple Silicon Macs to install Rosetta.
# Safe to re-run: it resumes after a dropped connection.
#
#   bash ~/skill-workshop-dec-2026/14th_Setup_Installation/install.sh
#
# Written for bash 3.2, the version macOS ships.

set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PREFIX="$HOME/miniforge3"
os="$(uname -s)"
arch="$(uname -m)"
echo "== Device: $os $arch"

case "$os" in
  Linux)
    mf_os=Linux
    # WSL 1 kernels say "Microsoft" without "WSL2"; WSL 1 is too slow/incompatible for these tools.
    if grep -qi microsoft /proc/version && ! uname -r | grep -q WSL2; then
      echo "This Ubuntu runs on WSL 1. In PowerShell run:  wsl --set-version <distro name> 2   then re-run."; exit 1
    fi
    # Repo cloned onto the Windows drive (/mnt/c/...) is slow and breaks file permissions.
    case "$HERE" in /mnt/*) echo "The workshop folder is on the Windows drive ($HERE). Clone it into ~ instead (see SETUP.md)."; exit 1 ;; esac
    ram_gb=$(awk '/MemTotal/ {print int($2/1048576)}' /proc/meminfo)
    ;;
  Darwin)
    mf_os=MacOSX
    ram_gb=$(( $(sysctl -n hw.memsize) / 1073741824 ))
    # Apple Silicon: the workshop tools have no complete native ARM set (no modern QUAST, no ABRicate),
    # so the environments use Intel (osx-64) builds, which run through Rosetta 2.
    if [ "$(sysctl -n hw.optional.arm64 2>/dev/null)" = 1 ]; then
      arch=arm64   # even if this terminal itself runs under Rosetta
      if ! arch -x86_64 /usr/bin/true 2>/dev/null; then
        echo "== Installing Rosetta 2 (asks for your Mac password)"
        sudo softwareupdate --install-rosetta --agree-to-license
      fi
      export CONDA_SUBDIR=osx-64
    fi
    ;;
  *) echo "Run this inside Ubuntu (Windows) or Terminal (Mac), not PowerShell."; exit 1 ;;
esac

echo "== RAM: ${ram_gb} GB"
[ "$ram_gb" -ge 3 ] || echo "   Warning: under 4 GB. Fine for most days, genome assembly may fail."

case "$HOME" in *" "*) echo "Your home folder path has a space ($HOME); the tools break on it. Call an instructor."; exit 1 ;; esac

free_gb=$(df -Pk "$HOME" | awk 'NR==2 {print int($4/1048576)}')
echo "== Free disk: ${free_gb} GB"
[ "$free_gb" -ge 8 ] || { echo "Need at least 8 GB free. Delete some files and re-run."; exit 1; }

if command -v curl >/dev/null; then fetch() { curl -fL --retry 5 -o "$2" "$1"; }
elif command -v wget >/dev/null; then fetch() { wget -q --show-progress -O "$2" "$1"; }
else echo "Missing 'wget'. Run:  sudo apt update && sudo apt install -y wget   then re-run."; exit 1; fi

# 1. Miniforge (conda-forge build of conda: no Anaconda licence prompt, includes mamba).
if [ ! -x "$PREFIX/bin/conda" ]; then
  echo "== Installing Miniforge into $PREFIX"
  fetch "https://github.com/conda-forge/miniforge/releases/latest/download/Miniforge3-$mf_os-$arch.sh" /tmp/miniforge.sh
  bash /tmp/miniforge.sh -b -p "$PREFIX"
  rm -f /tmp/miniforge.sh
else
  echo "== Miniforge already installed"
fi
# shellcheck disable=SC1091
source "$PREFIX/etc/profile.d/conda.sh"
conda init bash zsh >/dev/null          # macOS uses zsh, Ubuntu uses bash
conda config --set channel_priority strict

# 2. The environments. 'update' also creates them, and resumes partial downloads.
echo "== Creating the 'workshop' environment (10-30 min, ~2 GB download)"
conda env update -n workshop -f "$HERE/environment.yml"
echo "== Creating the 'abricate' environment (Day 8)"
conda env update -n abricate -f "$HERE/environment-abricate.yml"
if [ "${CONDA_SUBDIR:-}" = osx-64 ]; then   # keep later installs in these envs Intel too
  for e in workshop abricate; do conda config --file "$PREFIX/envs/$e/.condarc" --set subdir osx-64; done
fi

# 3. Verify.
echo
bash "$HERE/check.sh"
echo
echo "Done. Close this terminal, open a new one, then run:  conda activate workshop"
