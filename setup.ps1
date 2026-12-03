<#
  Workshop setup: Hermes + SolidWorks skills.  Run from this folder in PowerShell.

  Attendee laptop:   powershell -ExecutionPolicy Bypass -File .\setup.ps1
  Instructor laptop: powershell -ExecutionPolicy Bypass -File .\setup.ps1 -Instructor
  Into a profile:    ... .\setup.ps1 -Profile solidworks-workshop
  Check a model:     ... .\setup.ps1 -ModelUrl http://<GB10-IP>:8000

  SolidPilot is INSTALLED to C:\SolidPilot but not connected. Attendees connect it in class (CONNECT_SOLIDWORKS.md).
  Put your pre-built SolidworksExecution bin\Debug files in .\solidpilot-bin\ so laptops don't need Visual Studio.
#>
param(
    [string]$Profile  = "",      # Hermes profile name; blank = HERMES_HOME or the default home
    [string]$ModelUrl = "",      # optional: check that an OpenAI-compatible server answers
    [switch]$Instructor          # also install the example design standards
)

$ErrorActionPreference = "Stop"
$Kit     = $PSScriptRoot
$WorkDir = "C:\SW"

function Step($m) { Write-Host "`n==> $m" -ForegroundColor Cyan }
function Ok($m)   { Write-Host "    [OK] $m" -ForegroundColor Green }
function Warn($m) { Write-Host "    [!!] $m" -ForegroundColor Yellow }

# 1. SolidWorks (check only; it's licensed software)
Step "Checking SolidWorks 2026"
if (Test-Path "HKLM:\SOFTWARE\SolidWorks\SOLIDWORKS 2026") { Ok "Found" }
else { Warn "SolidWorks 2026 not found. Install 2026 SP3.2 before the workshop." }

# 2. Hermes (its installer also provides Git and Python)
Step "Hermes"
if (Get-Command hermes -ErrorAction SilentlyContinue) { Ok "Already installed" }
else {
    $text = (Invoke-RestMethod "https://raw.githubusercontent.com/NousResearch/hermes-agent/main/scripts/install.ps1").TrimStart([char]0xFEFF)
    & ([scriptblock]::Create($text)) -NonInteractive
    $env:PATH = "$env:LOCALAPPDATA\hermes\bin;$env:PATH"
    Ok "Installed. Open a NEW PowerShell window afterwards."
}

# 2b. SolidPilot (installed here; attendees only CONNECT it in class)
Step "SolidPilot at C:\SolidPilot"
$SP = "C:\SolidPilot"
if (-not (Get-Command python -ErrorAction SilentlyContinue)) {
    winget install --id Python.Python.3.12 -e --accept-source-agreements --accept-package-agreements
    $env:PATH = "$env:LOCALAPPDATA\Programs\Python\Python312;$env:LOCALAPPDATA\Programs\Python\Python312\Scripts;$env:PATH"
}
if (-not (Test-Path $SP)) {
    git clone https://github.com/eyfel/mcp-server-solidworks $SP
    $pin = "$Kit\solidpilot-bin\COMMIT.txt"
    if (Test-Path $pin) { git -C $SP checkout (Get-Content $pin).Trim(); Ok "Pinned to the tested SolidPilot version" }
}
python -m pip install -r "$SP\adapters\claude\requirements.txt"
Ok "Python adapter ready"
$exeDir = "$SP\execution\solidworks\SolidworksExecution\bin\Debug"
if (Test-Path "$exeDir\SolidworksExecution.exe") { Ok "Execution server already built" }
elseif (Test-Path "$Kit\solidpilot-bin\SolidworksExecution.exe") {
    New-Item -ItemType Directory -Force -Path $exeDir | Out-Null
    Copy-Item "$Kit\solidpilot-bin\*" $exeDir -Recurse -Force
    Ok "Copied pre-built execution server"
} else {
    $msb = "C:\Program Files\Microsoft Visual Studio\2022\Community\MSBuild\Current\Bin\MSBuild.exe"
    if (Test-Path $msb) { & $msb "$SP\execution\solidworks\SolidworksExecution.sln" /t:Build /p:Configuration=Debug; Ok "Built execution server" }
    else { Warn "No pre-built server in solidpilot-bin\ and no Visual Studio 2022. SolidPilot won't run on this laptop." }
}

# 3. Where Hermes reads its files
if     ($Profile)         { $H = Join-Path $env:LOCALAPPDATA "hermes\profiles\$Profile" }
elseif ($env:HERMES_HOME) { $H = $env:HERMES_HOME }
elseif (Test-Path (Join-Path $env:LOCALAPPDATA "hermes\profiles\solidworks-workshop")) { $H = Join-Path $env:LOCALAPPDATA "hermes\profiles\solidworks-workshop" }
else                      { $H = Join-Path $env:LOCALAPPDATA "hermes" }
Step "Installing into $H"
New-Item -ItemType Directory -Force -Path $H | Out-Null

# 4. SOUL.md (back up any existing one)
if (Test-Path "$H\SOUL.md") { Copy-Item "$H\SOUL.md" "$H\SOUL.md.bak" -Force; Ok "Backed up SOUL.md -> SOUL.md.bak" }
Copy-Item "$Kit\hermes\SOUL.md" "$H\SOUL.md" -Force
Ok "SOUL.md"

# 5. Skills
$S = Join-Path $H "skills\solidworks"
New-Item -ItemType Directory -Force -Path "$S\solidworks-part-builder" | Out-Null
Copy-Item "$Kit\skills\solidworks-part-builder\SKILL.md" "$S\solidworks-part-builder\" -Force
Ok "solidworks-part-builder"
if ($Instructor) {
    New-Item -ItemType Directory -Force -Path "$S\example-design-standards" | Out-Null
    Copy-Item "$Kit\exercise\example-design-standards\SKILL.md" "$S\example-design-standards\" -Force
    Ok "example-design-standards (instructor)"
}

# 6. Work folder, project file, handouts
Step "Setting up $WorkDir"
New-Item -ItemType Directory -Force -Path "$WorkDir\handouts" | Out-Null
Copy-Item "$Kit\hermes\AGENTS.md" "$WorkDir\" -Force
Copy-Item "$Kit\exercise\*", "$Kit\CONNECT_SOLIDWORKS.md" "$WorkDir\handouts\" -Recurse -Force
Ok "AGENTS.md and handouts"

# 7. Optional model check
if ($ModelUrl) {
    Step "Checking model server at $ModelUrl"
    try { $m = Invoke-RestMethod "$ModelUrl/v1/models" -TimeoutSec 10; Ok "Answered: $($m.data[0].id)" }
    catch { Warn "No answer from $ModelUrl/v1/models" }
}

Step "Done. Start Hermes from $WorkDir. SolidPilot is connected in class (handouts\CONNECT_SOLIDWORKS.md)."
