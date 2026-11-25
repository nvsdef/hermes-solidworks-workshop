<#
  Workshop laptop setup: Hermes + SolidWorks (SolidPilot) + skills.

  Run from this folder in PowerShell:
      powershell -ExecutionPolicy Bypass -File .\setup.ps1 -ModelUrl http://<GB10-IP>:8000
  Instructor/demo laptop (also installs the example design standards):
      powershell -ExecutionPolicy Bypass -File .\setup.ps1 -ModelUrl http://<GB10-IP>:8000 -Instructor
  SolidPilot is deliberately NOT installed. Attendees connect it in class.
#>
param(
    [string]$ModelUrl = "http://192.168.100.2:8000",   # CHANGE to the GB10's tethered IP
    [switch]$Instructor
)

$ErrorActionPreference = "Stop"
$Kit        = $PSScriptRoot
$HermesHome = Join-Path $env:LOCALAPPDATA "hermes"
$SkillsDir  = Join-Path $HermesHome "skills\solidworks"
$WorkDir    = "C:\SW"

function Step($msg) { Write-Host "`n==> $msg" -ForegroundColor Cyan }
function Ok($msg)   { Write-Host "    [OK] $msg" -ForegroundColor Green }
function Warn($msg) { Write-Host "    [!!] $msg" -ForegroundColor Yellow }

# 1. SolidWorks present? (check only; it is licensed software and installed separately)
Step "Checking SolidWorks 2026"
if (Test-Path "HKLM:\SOFTWARE\SolidWorks\SOLIDWORKS 2026") { Ok "SolidWorks 2026 found" }
else { Warn "SolidWorks 2026 not found in the registry. Install SolidWorks 2026 SP3.2 before the workshop." }

# 2. Hermes (its installer also provides Git and Python)
Step "Installing Hermes (includes Git and Python)"
if (Get-Command hermes -ErrorAction SilentlyContinue) { Ok "Hermes already installed: $((hermes --version) 2>$null)" }
else {
    $text = (Invoke-RestMethod "https://raw.githubusercontent.com/NousResearch/hermes-agent/main/scripts/install.ps1")
    $text = $text.TrimStart([char]0xFEFF)                     # strip BOM so the scriptblock parses
    & ([scriptblock]::Create($text)) -NonInteractive
    $env:PATH = "$HermesHome\bin;$env:PATH"                   # make hermes usable in this window
    Ok "Hermes installed. Open a NEW PowerShell window afterwards."
}

# 3. SolidPilot is NOT set up here. Attendees connect it themselves in class.

# 4. Work folder + project file
Step "Creating $WorkDir"
New-Item -ItemType Directory -Force -Path $WorkDir | Out-Null
Copy-Item "$Kit\hermes\AGENTS.md" "$WorkDir\AGENTS.md" -Force
Ok "AGENTS.md -> $WorkDir"

# 5. SOUL.md (back up any existing one)
Step "Installing SOUL.md"
New-Item -ItemType Directory -Force -Path $HermesHome | Out-Null
$soul = Join-Path $HermesHome "SOUL.md"
if (Test-Path $soul) { Copy-Item $soul "$soul.bak" -Force; Ok "Backed up existing SOUL.md to SOUL.md.bak" }
Copy-Item "$Kit\hermes\SOUL.md" $soul -Force
Ok "SOUL.md -> $HermesHome"

# 6. Skills
Step "Installing skills"
$pb = Join-Path $SkillsDir "solidworks-part-builder"
New-Item -ItemType Directory -Force -Path $pb | Out-Null
Copy-Item "$Kit\skills\solidworks-part-builder\SKILL.md" "$pb\SKILL.md" -Force
Ok "solidworks-part-builder"
if ($Instructor) {
    $ex = Join-Path $SkillsDir "example-design-standards"
    New-Item -ItemType Directory -Force -Path $ex | Out-Null
    Copy-Item "$Kit\exercise\example-design-standards\SKILL.md" "$ex\SKILL.md" -Force
    Ok "example-design-standards (instructor only)"
}

# 7. Handouts
Step "Copying handouts to $WorkDir\handouts"
New-Item -ItemType Directory -Force -Path "$WorkDir\handouts" | Out-Null
Copy-Item "$Kit\exercise\*" "$WorkDir\handouts\" -Recurse -Force
Copy-Item "$Kit\CONNECT_SOLIDWORKS.md" "$WorkDir\handouts\" -Force
Ok "Template, example standards, add-on prompts, connection steps"

# 8. Model on the GB10 reachable?
Step "Checking the model server at $ModelUrl"
try {
    $models = Invoke-RestMethod "$ModelUrl/v1/models" -TimeoutSec 10
    Ok "Model server answered: $($models.data[0].id)"
} catch { Warn "Can't reach $ModelUrl/v1/models. Check the cable, the GB10's IP, and that vLLM is running." }

# 9. What's left
Step "Done. Remaining one-time steps on this laptop:"
Write-Host "    1. Open a NEW PowerShell window."
Write-Host "    2. Point Hermes at the GB10:  hermes setup   (custom OpenAI-compatible endpoint: $ModelUrl/v1)"
Write-Host "    3. Turn off the terminal tool: hermes tools"
Write-Host "    4. SolidWorks: open it once, set the default part template to MMGS."
Write-Host "    Attendees connect SolidWorks themselves in class (handouts\CONNECT_SOLIDWORKS.md)."
