# =====================================================
# run_setup_with_autosave.ps1  (failsafe version)
# =====================================================

# Robustly determine script folder even if run interactively
if (-not $PSScriptRoot -or [string]::IsNullOrWhiteSpace($PSScriptRoot)) {
    try {
        $PSScriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Definition
    } catch {
        $PSScriptRoot = (Get-Location).Path
    }
}

# If still empty, hard-code your working directory here as last resort
if ([string]::IsNullOrWhiteSpace($PSScriptRoot)) {
    $PSScriptRoot = "C:\Users\Delbert A\OneDrive\Desktop\StudentAthleteAuto"
}

# --- Prepare folders and filenames ---
$logDir     = Join-Path $PSScriptRoot "Logs"
if (-not (Test-Path $logDir)) { New-Item -ItemType Directory -Path $logDir | Out-Null }

$timestamp  = Get-Date -Format "yyyyMMdd-HHmm"
$logFile    = Join-Path $logDir ("{0}_setup.log" -f $timestamp)
$setupScript = Join-Path $PSScriptRoot "setup_handbook_pipeline.ps1"

Write-Host "`n🧠 Running setup from $PSScriptRoot"
Write-Host "Logs → $logFile`n" -ForegroundColor Yellow

try {
    if (Test-Path $setupScript) {
        & $setupScript 2>&1 | Tee-Object -FilePath $logFile
    } else {
        Write-Host "⚠️ setup_handbook_pipeline.ps1 not found at $setupScript" -ForegroundColor Red
        Add-Content $logFile "Missing: $setupScript"
    }
} catch {
    Write-Host "[ERROR] $($_.Exception.Message)" -ForegroundColor Red
    Add-Content $logFile "ERROR: $($_.Exception.Message)"
}

Write-Host "`n-----------------------------------------------"
Write-Host "Run complete. Log saved at:`n  $logFile" -ForegroundColor Cyan

$choice = Read-Host "Press [R] to rerun, [O] to open the log, or any other key to exit"
switch ($choice.ToUpper()) {
    "R" { & $PSCommandPath }
    "O" { notepad $logFile }
    default { Write-Host "Exiting..." }
}
