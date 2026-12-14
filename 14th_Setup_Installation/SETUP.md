# Participant laptop setup

Setup ends with two conda environments containing every tool for the course:
- `workshop`: everything (`conda activate workshop`)
- `abricate`: ABRicate only, for Day 8 (`conda activate abricate`). It is separate because it needs a 2013 version of samtools that would break everything else.

| Your laptop | Step 0 (check) | Step 1 (get a terminal) | Step 2 (install) |
|---|---|---|---|
| **Windows 10 (2004+) / 11** | [Windows check](#step-0-windows) | [Install Ubuntu (WSL)](#step-1-windows-install-ubuntu-wsl) | [Same for all](#step-2-install-the-workshop-tools-same-on-every-laptop) |
| **Mac** (Intel or Apple M1–M4) | [Mac/Linux check](#step-0-mac-or-linux) | [Mac](#step-1-mac) | [Same for all](#step-2-install-the-workshop-tools-same-on-every-laptop) |
| **Linux laptop** | [Mac/Linux check](#step-0-mac-or-linux) | Open a terminal | [Same for all](#step-2-install-the-workshop-tools-same-on-every-laptop) |
| **Chromebook** | Turn on Linux first: Settings → Advanced → Developers → **Linux development environment** (give it ≥ 12 GB), then treat it as a Linux laptop | | |
| Tablet, phone, 32-bit Windows | Not possible: pair with a neighbour | | |

**Minimum, every laptop:** 10 GB free disk, 8 GB RAM recommended (4 GB works except genome assembly), admin rights once (Windows: to install WSL; Apple M-series Mac: to install Rosetta).

## Step 0: check your laptop (before the workshop, 1 minute)

Both checks only read your settings and change nothing. **Send a screenshot of the result to the organisers.** Fix any red `FIX` lines using the hint on that line, or the troubleshooting table below.

### Step 0: Windows

Open **PowerShell** (Start menu, type PowerShell; no admin needed) and paste:

```powershell
irm https://raw.githubusercontent.com/igibworks/skill-workshop-dec-2026/main/14th_Setup_Installation/preflight.ps1 | iex
```

It checks: Windows version and 64-bit, processor (ARM or not), RAM, disk, **virtualization** (does the CPU support VT-x/AMD-V, is it switched on in the BIOS, is Windows' Virtual Machine Platform on), admin rights, whether WSL/Ubuntu is installed and is WSL 2, and whether the network allows the downloads. If it shows `WSL: Ubuntu-24.04 (WSL 2)`, skip Step 1.

### Step 0: Mac or Linux

Open **Terminal** (Mac: Cmd+Space, type Terminal) and paste:

```bash
curl -fsSL https://raw.githubusercontent.com/igibworks/skill-workshop-dec-2026/main/14th_Setup_Installation/preflight.sh | bash
```

On a Mac it checks: macOS version, Intel or Apple Silicon, Rosetta 2, admin account, Command Line Tools (git), virtualization support, RAM, disk, existing Anaconda installs, and network. On Linux: distribution, processor, sudo rights, git/wget, WSL version or CPU virtualization, RAM, disk, network.

## Step 1: Windows: install Ubuntu (WSL)

Needs admin, once.

1. Right-click **Start** → **Terminal (Admin)** or **Windows PowerShell (Admin)**.
2. Run:
   ```powershell
   wsl --install -d Ubuntu-24.04
   ```
   (This also turns on WSL and the Virtual Machine Platform if the laptop does not have them yet.)
3. Restart the laptop when asked.
4. Open **Ubuntu 24.04** from the Start menu. Wait for it to finish, then choose a **username** (lowercase, no spaces, e.g. `priya`) and a password. Nothing appears while you type the password: that is normal. Write it down: it is needed for `sudo`.

From here on, everything is typed **in the Ubuntu window**, not PowerShell.

## Step 1: Mac

Open **Terminal**. If Step 0 said Command Line Tools are missing, run `xcode-select --install`, click **Install** in the pop-up, and wait for it to finish (about 10 minutes). That is all: Macs already have a Unix terminal.

## Step 2: install the workshop tools (same on every laptop)

**Windows (Ubuntu window) and Linux** only, first:
```bash
sudo apt update && sudo apt install -y git wget
```
(Asks for your Ubuntu/Linux password. Fedora: `sudo dnf install -y git wget`.)

**Everyone:**
```bash
git clone https://github.com/igibworks/skill-workshop-dec-2026.git ~/skill-workshop-dec-2026
bash ~/skill-workshop-dec-2026/14th_Setup_Installation/install.sh
```

Takes 10–30 minutes and ends with an `OK` / `FAIL` line per tool. On Apple M-series Macs it first asks for your Mac password once, to install Rosetta 2 (the tools run as Intel programs). **If the download drops, run the last command again**: it continues where it stopped. Then close the terminal, reopen it, and run `conda activate workshop`.

Before each day: `cd ~/skill-workshop-dec-2026 && git pull`

## Troubleshooting clinic

| Symptom | Fix |
|---|---|
| **Windows** | |
| `0x80370102`, "Please enable the Virtual Machine Platform", "virtualization not enabled", or Step 0 `Virtualization: supported but OFF in BIOS` | Enable virtualization in the BIOS: restart, press F2 / F10 / F12 / Del / Esc (depends on brand), turn on **Intel VT-x** / **Intel Virtualization Technology** / **AMD-V** / **SVM Mode**, save. Check in Task Manager → Performance → CPU: "Virtualization: Enabled". |
| Step 0 `this CPU has no VT-x / AMD-V` | This laptop cannot run WSL 2. Pair with a neighbour. |
| `0x800701bc` or "WSL 2 requires an update to its kernel" | `wsl --update` in admin PowerShell, then retry. |
| `wsl --install` just prints help text | Windows is too old. Run Windows Update, or check `winver` shows 2004 / build 19041 or newer. |
| `wsl --install` hangs or Microsoft Store is blocked | `wsl --install -d Ubuntu-24.04 --web-download` |
| `0x80070005` / access denied | PowerShell was not opened as Administrator. |
| Forgot the Ubuntu password | Admin PowerShell: `wsl -d Ubuntu-24.04 -u root passwd <username>` |
| "This Ubuntu runs on WSL 1" | PowerShell: `wsl --set-version Ubuntu-24.04 2` (use the name `wsl -l -v` shows). |
| "The workshop folder is on the Windows drive" | Re-clone with the exact Step 2 command (into `~`, not `/mnt/c/...`). |
| Can't find files in Windows Explorer | In Ubuntu, `explorer.exe .` opens the current folder. Or type `\\wsl$` in the Explorer address bar. |
| Laptop slow after class | WSL keeps up to half the RAM. `wsl --shutdown` in PowerShell frees it. |
| **Mac** | |
| `xcrun: error: invalid active developer path` or a pop-up when typing `git` | Command Line Tools missing: `xcode-select --install`, then retry. |
| `bad CPU type in executable` | Rosetta 2 missing: `softwareupdate --install-rosetta --agree-to-license`, then re-run install.sh. |
| `sudo` refuses / "not in the sudoers file" | Not an admin account. An admin must run `softwareupdate --install-rosetta --agree-to-license` once. |
| `conda activate` uses the wrong conda (an old Anaconda) | Step 0 warned about it. Run `~/miniforge3/bin/conda init zsh`, then reopen Terminal. |
| "Your home folder path has a space" | Tell the organisers (a new user account without spaces fixes it). |
| **Everyone** | |
| `irm`/`iex` or `curl` blocked, or `Cannot reach` in Step 0 | Institute network or proxy blocks GitHub/conda. Try a phone hotspot to confirm, and tell the organisers. |
| `Missing 'wget'` | `sudo apt update && sudo apt install -y wget`, then re-run. |
| `libmamba Security Warning: This transaction includes executing package scripts`, "Open MPI is built with CUDA awareness", or "Did you know? You can install many PyPI packages" | Normal messages, ignore them. |
| `conda: command not found` | Close and reopen the terminal. Still missing: `source ~/miniforge3/bin/activate` |
| `Need at least 8 GB free` | Free disk space (Downloads, videos), then re-run. |
| Download very slow / times out | Room Wi-Fi is overloaded. Re-run later, or use the USB copy (instructors). |
| One tool shows `FAIL` | Re-run install.sh. Still failing: `conda env remove -n workshop -y`, then install.sh again. |
| `abricate: command not found` | It is in its own environment: `conda activate abricate`. |
| SPAdes stops with `Killed` | Not enough RAM. Use `spades.py ... -t 2 -m 3`, or close Chrome. |

Re-check any time: `bash ~/skill-workshop-dec-2026/14th_Setup_Installation/check.sh`

## For instructors: before the workshop

- **Discovery first.** Send participants Step 0 a few days ahead and collect the screenshots. That tells you who has Windows, Mac, Linux or something else; who lacks admin rights or has virtualization off (fix before day 1, not in the room); who has WSL 1, ARM laptops or low RAM; and whether the network blocks downloads. If the registration form can still be edited, add: laptop OS, RAM, and "do you have admin rights on it?".
- **Command names** (checked against what the packages install): `spades.py`, `quast.py`, `amrfinder`, `iqtree` (IQ-TREE 3; also `iqtree3`; there is **no** `iqtree2`), `kraken2` (also `k2`), `ktImportText` / `ktImportTaxonomy`. Day 8 needs `conda activate abricate` for ABRicate and `conda activate workshop` for AMRFinderPlus.
- **Same versions everywhere.** `environment.yml` sets minimum versions; without them the solver gave Macs samtools 0.1.19 and FreeBayes 1.0.2. Resolved versions (Dec 2026): samtools 1.21–1.24, bcftools 1.21–1.25, AMRFinderPlus 4.2.7, SPAdes 4.3.0, QUAST 5.3.0, IQ-TREE 3.1.4, Kraken2 2.17.2.
- **Apple Silicon Macs** use Intel (osx-64) builds through Rosetta 2: there is no complete native ARM set (no modern QUAST, no ABRicate). Slower than native but fine for workshop data.
- **Bandwidth.** 30+ laptops each downloading ~2 GB over one Wi-Fi will fail. Ask participants to do Steps 0–2 at home. Keep a USB backup per platform (Linux x86_64 for WSL; macOS x86_64 for all Macs): on one working install run `conda install -n base -y conda-pack && conda pack -n workshop -o workshop.tar.gz` (and the same for `abricate`). Copy those and the Miniforge installer to USB. On a participant laptop (Windows: USB shows up as `/mnt/d` or similar in Ubuntu; Mac: `/Volumes/<name>`):
  ```bash
  bash /mnt/d/Miniforge3-Linux-x86_64.sh -b -p ~/miniforge3
  mkdir -p ~/miniforge3/envs/workshop && tar -xzf /mnt/d/workshop.tar.gz -C ~/miniforge3/envs/workshop
  ~/miniforge3/envs/workshop/bin/conda-unpack && ~/miniforge3/bin/conda init bash zsh
  ```
- **ARM laptops** (Snapdragon Windows, ARM Chromebooks) get ARM Linux; the environment solves there, but the USB pack above will not work on them. Run install.sh on one beforehand if any participant has one.
- **Databases are not in the environments.** AMRFinderPlus needs `amrfinder -u` (~250 MB) before Day 8. Kraken2 needs a database before Day 10 (smallest general one is ~8 GB): distribute it by USB, not Wi-Fi.
- **Tool list** in `environment.yml` is a best guess from the day titles. Edit it once session materials are final; participants re-run install.sh to pick up changes.
