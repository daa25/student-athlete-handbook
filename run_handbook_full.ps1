if (-not \) { \ = Split-Path -Parent \System.Management.Automation.InvocationInfo.MyCommand.Path }
\ = Join-Path \ "Logs"
if (-not (Test-Path \)) { New-Item -ItemType Directory -Path \ | Out-Null }
\ = Get-Date -Format "yyyyMMdd-HHmm"
\ = Join-Path \ ("{0}_autorun.log" -f \)
\ = Join-Path \ "setup_handbook_pipeline.ps1"
Write-Host "Running scheduled Student-Athlete build..."
& \ 2>&1 | Tee-Object -FilePath \
