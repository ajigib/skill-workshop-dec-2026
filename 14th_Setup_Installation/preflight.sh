#!/bin/bash
# Skill India 2026 - pre-workshop laptop check for macOS and Linux (also works inside WSL Ubuntu).
# READ-ONLY: changes nothing, needs no admin, no git. Open Terminal and paste:
#   curl -fsSL https://raw.githubusercontent.com/igibworks/skill-workshop-dec-2026/main/14th_Setup_Installation/preflight.sh | bash
# Then send a screenshot of the result to the organisers.
# Written for bash 3.2, the version macOS ships.

fixes=0
ok()   { printf "  \033[32mOK  \033[0m  %s\n" "$1"; }
warn() { printf "  \033[33mWARN\033[0m  %s  ->  %s\n" "$1" "$2"; }
fix()  { printf "  \033[31mFIX \033[0m  %s  ->  %s\n" "$1" "$2"; fixes=$((fixes + 1)); }

os=$(uname -s)
arch=$(uname -m)
printf "\nSkill India 2026 - laptop check\n\n"

# --- System, processor, admin -------------------------------------------------
if [ "$os" = Darwin ]; then
  ver=$(sw_vers -productVersion); major=${ver%%.*}; minor=$(echo "$ver" | cut -d. -f2)
  if [ "$major" -ge 11 ]; then ok "macOS $ver"
  elif [ "$major" -eq 10 ] && [ "${minor:-0}" -ge 15 ]; then warn "macOS $ver" "old; most tools work but update macOS if you can"
  else fix "macOS $ver" "too old for the workshop tools: update macOS"; fi

  chip=$(sysctl -n machdep.cpu.brand_string 2>/dev/null)
  if [ "$(sysctl -n hw.optional.arm64 2>/dev/null)" = 1 ]; then
    ok "Apple Silicon ($chip)"
    if arch -x86_64 /usr/bin/true 2>/dev/null; then ok "Rosetta 2: installed"
    else warn "Rosetta 2: not installed" "install.sh installs it (needs your Mac password)"; fi
  else
    ok "Intel Mac ($chip)"
  fi

  if id -Gn | tr ' ' '\n' | grep -qx admin; then ok "Admin account: yes"
  else warn "Admin account: no" "an admin must install Rosetta / developer tools for you"; fi

  if xcode-select -p >/dev/null 2>&1; then ok "Command Line Tools (git): installed"
  else warn "Command Line Tools (git): missing" "run:  xcode-select --install   (about 10 min)"; fi

  ram_gb=$(( $(sysctl -n hw.memsize) / 1073741824 ))
  # Virtualization: native macOS does not need it; reported in case a Linux VM is needed later.
  if [ "$(sysctl -n kern.hv_support 2>/dev/null)" = 1 ]; then ok "Virtualization (Hypervisor.framework): supported"
  else warn "Virtualization: not supported" "fine for this workshop, but no Linux VM fallback"; fi

elif [ "$os" = Linux ]; then
  # shellcheck disable=SC1091
  distro=$( (. /etc/os-release 2>/dev/null && echo "$PRETTY_NAME") || echo "Linux")
  ok "$distro"
  case "$arch" in
    x86_64)  ok "Processor: $arch" ;;
    aarch64) warn "Processor: $arch (ARM)" "a few tools may be missing: tell the organisers" ;;
    *)       fix "Processor: $arch" "unsupported: pair with a neighbour" ;;
  esac

  if id -Gn | tr ' ' '\n' | grep -qxE 'sudo|wheel|admin'; then ok "Admin (sudo) rights: yes"
  else warn "Admin (sudo) rights: no" "ask an admin to install git and wget for you"; fi

  for t in git wget; do
    if command -v "$t" >/dev/null; then ok "$t: installed"
    else warn "$t: missing" "run:  sudo apt update && sudo apt install -y git wget"; fi
  done

  ram_gb=$(awk '/MemTotal/ {print int($2/1048576)}' /proc/meminfo)
  # Virtualization: inside WSL check the WSL version; on a real Linux laptop check the CPU flag.
  if grep -qi microsoft /proc/version; then
    if uname -r | grep -q WSL2; then ok "Running inside WSL 2"
    else fix "Running inside WSL 1" "in PowerShell:  wsl --set-version <distro> 2"; fi
  elif grep -qwE 'vmx|svm' /proc/cpuinfo; then
    if [ -e /dev/kvm ]; then ok "Virtualization: supported and enabled (KVM)"
    else ok "Virtualization: supported by the CPU (not needed for native Linux)"; fi
  else
    warn "Virtualization: not reported" "fine on native Linux"
  fi
else
  fix "Operating system: $os" "not supported: on Windows use preflight.ps1 instead"
  ram_gb=0
fi

# --- Shared checks --------------------------------------------------------------
if [ "$ram_gb" -ge 8 ]; then ok "RAM: $ram_gb GB"
elif [ "$ram_gb" -ge 4 ]; then warn "RAM: $ram_gb GB" "OK for most days, tight for genome assembly"
else fix "RAM: $ram_gb GB" "under 4 GB: pair with a neighbour"; fi

free_gb=$(df -Pk "$HOME" | awk 'NR==2 {print int($4/1048576)}')
if [ "$free_gb" -ge 10 ]; then ok "Free disk: $free_gb GB"
else fix "Free disk: $free_gb GB" "free up at least 10 GB"; fi

case "$HOME" in
  *" "*) fix "Home folder has a space: $HOME" "tools break on spaces: tell the organisers" ;;
  *)     ok "Home folder: $HOME" ;;
esac

# An older Anaconda can hijack 'conda' in new terminals; the installer uses its own ~/miniforge3.
for d in "$HOME/anaconda3" "$HOME/miniconda3" /opt/anaconda3 /opt/miniconda3; do
  [ -d "$d" ] && warn "Existing conda at $d" "fine, but tell the organisers if 'conda activate workshop' fails"
done

# Network: any HTTP reply means reachable; only no reply (000) means blocked.
for url in https://github.com https://conda.anaconda.org; do
  if command -v curl >/dev/null; then code=$(curl -s -o /dev/null -m 15 -w '%{http_code}' "$url")
  else code=$(wget -q -S --spider -T 15 "$url" 2>&1 | awk '/HTTP\// {c=$2} END {print c+0}'); fi
  if [ "${code:-0}" != 000 ] && [ "${code:-0}" != 0 ]; then ok "Can reach $url"
  else fix "Cannot reach $url" "network/proxy blocks it: tell the organisers"; fi
done

echo
if [ "$fixes" -eq 0 ]; then printf "\033[32mREADY: go to the next step in SETUP.md.\033[0m\n"
else printf "\033[31m%s thing(s) to fix before the workshop (red lines above).\033[0m\n" "$fixes"; fi
printf "Send a screenshot of this window to the organisers.\n\n"
