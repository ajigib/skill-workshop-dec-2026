# Skill India 2026 - pre-workshop laptop check for Windows.
# READ-ONLY: changes nothing, needs no admin, no git, no WSL.
# Run in a normal PowerShell window:
#   irm https://raw.githubusercontent.com/igibworks/skill-workshop-dec-2026/main/14th_Setup_Installation/preflight.ps1 | iex
# Then send a screenshot of the result to the organisers.

$fixes = New-Object System.Collections.ArrayList
function Report($status, $what, $fix) {
    $color = @{ OK = 'Green'; WARN = 'Yellow'; FIX = 'Red' }[$status]
    $line = "  {0,-5} {1}" -f $status, $what
    if ($fix) { $line += "  ->  $fix" }
    Write-Host $line -ForegroundColor $color
    if ($status -eq 'FIX') { [void]$fixes.Add($what) }
}

Write-Host "`nSkill India 2026 - laptop check`n"
$os  = Get-CimInstance Win32_OperatingSystem
$cs  = Get-CimInstance Win32_ComputerSystem
$cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
$build = [int]$os.BuildNumber

# Windows version: WSL 2 needs Windows 10 2004 (build 19041) or newer, 64-bit.
if ($build -ge 19041) { Report OK "$($os.Caption) (build $build)" }
else { Report FIX "$($os.Caption) (build $build)" "too old for WSL 2: run Windows Update" }
if ([Environment]::Is64BitOperatingSystem) { Report OK "64-bit Windows" }
else { Report FIX "32-bit Windows" "WSL cannot run: pair with a neighbour" }

# CPU: Snapdragon/ARM laptops work but some tools may be missing.
if ($cpu.Architecture -eq 12) { Report WARN "ARM processor ($($cpu.Name.Trim()))" "tell the organisers" }
else { Report OK "Processor: $($cpu.Name.Trim())" }

# RAM and disk.
$ram = [math]::Round($cs.TotalPhysicalMemory / 1GB)
if ($ram -ge 8) { Report OK "RAM: $ram GB" }
elseif ($ram -ge 4) { Report WARN "RAM: $ram GB" "OK for most days, tight for genome assembly" }
else { Report FIX "RAM: $ram GB" "under 4 GB: pair with a neighbour" }
$free = [math]::Round((Get-PSDrive C).Free / 1GB)
if ($free -ge 10) { Report OK "Free space on C: $free GB" }
else { Report FIX "Free space on C: $free GB" "free up at least 10 GB" }

# Virtualization. WSL 2 is a small virtual machine, so it needs all three layers:
#   CPU supports it -> it is switched on in the BIOS/UEFI -> Windows' Virtual Machine Platform is on.
# Once a hypervisor runs, Windows hides the CPU flags (they read False), so trust HypervisorPresent first.
if ($cs.HypervisorPresent) {
    Report OK "Virtualization: working (hypervisor already running)"
} elseif ($cpu.VMMonitorModeExtensions -eq $false) {
    Report FIX "Virtualization: this CPU has no VT-x / AMD-V" "laptop cannot run WSL 2: pair with a neighbour"
} elseif ($cpu.VirtualizationFirmwareEnabled -eq $false) {
    Report FIX "Virtualization: supported but OFF in BIOS" "restart, open BIOS (F2/F10/F12/Del/Esc), enable Intel VT-x / AMD-V (SVM Mode)"
} else {
    Report OK "Virtualization: supported and enabled in BIOS"
    if ($cpu.SecondLevelAddressTranslationExtensions -eq $false) {
        Report WARN "CPU lacks SLAT (second-level address translation)" "WSL 2 may refuse to start: tell the organisers"
    }
}
$vmp = (Get-CimInstance Win32_OptionalFeature -Filter "Name='VirtualMachinePlatform'").InstallState
if ($vmp -eq 1) { Report OK "Windows feature 'Virtual Machine Platform': on" }
else { Report WARN "Windows feature 'Virtual Machine Platform': off" "Step 1 (wsl --install) turns it on" }

# Admin rights (needed only once, to install WSL). Locale-independent: Administrators SID.
$isAdminAccount = [bool](whoami /groups | Select-String 'S-1-5-32-544')

# WSL state. stdin from NUL so an "install now?" prompt can never hang; strip UTF-16 nulls.
$env:WSL_UTF8 = 1
$wslOut = (cmd /c "wsl.exe --list --verbose <NUL 2>&1" | Out-String) -replace "`0", ''
$wslOk = $LASTEXITCODE -eq 0
$ubuntu = $wslOut -split "`r?`n" | Where-Object { $_ -match 'Ubuntu' }
if (-not $wslOk -or -not $ubuntu) {
    if ($isAdminAccount) { Report OK "Admin rights: yes" }
    else { Report FIX "Admin rights: NO" "ask your IT/lab admin to run Step 1 for you" }
    if ($wslOk) { Report WARN "WSL installed, but no Ubuntu" "Step 1 adds it" }
    else { Report WARN "WSL: not installed" "Step 1 installs it" }
} else {
    foreach ($d in $ubuntu) {
        $name = ($d -replace '^\s*\*?\s*', '' -split '\s+')[0]
        $ver = ($d.Trim() -split '\s+')[-1]
        if ($ver -eq '2') { Report OK "WSL: $name (WSL 2)" }
        else { Report FIX "WSL: $name is WSL $ver" "run:  wsl --set-version $name 2" }
    }
    if (-not ($ubuntu -match 'Ubuntu-24\.04')) { Report WARN "No Ubuntu-24.04 (have: $(($ubuntu | ForEach-Object { ($_ -replace '^\s*\*?\s*','' -split '\s+')[0] }) -join ', '))" "Step 1 adds it alongside" }
}

# Internet: GitHub and conda (fails behind some institute proxies/firewalls).
foreach ($url in 'https://github.com', 'https://conda.anaconda.org') {
    try { $null = Invoke-WebRequest $url -UseBasicParsing -Method Head -TimeoutSec 15; Report OK "Can reach $url" }
    catch {
        # Any HTTP reply (even 403/404) means the site is reachable; only no reply is a problem.
        if ($_.Exception.Response) { Report OK "Can reach $url" }
        else { Report FIX "Cannot reach $url" "network/proxy blocks it: tell the organisers" }
    }
}

Write-Host ""
if ($fixes.Count -eq 0) { Write-Host "READY: go to Step 1 in SETUP.md." -ForegroundColor Green }
else { Write-Host "$($fixes.Count) thing(s) to fix before the workshop (red lines above)." -ForegroundColor Red }
Write-Host "Send a screenshot of this window to the organisers.`n"
