# ===============================================
# setup_handbook_pipeline.ps1
# Creates .env.reapsow, copies CSV, runs generator
# ===============================================

$UploadedCsvPath = "$PSScriptRoot\landing_page_affiliate_links.csv"
$GeneratorPath  = "$PSScriptRoot\generate_affiliate_site.py"
$OutDir         = "$PSScriptRoot\out-affiliate-site"

function Read-SecurePlain([string]$prompt){
  $sec = Read-Host -AsSecureString $prompt
  $ptr = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec)
  try { return [System.Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr) }
  finally { [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr) }
}

Write-Host "Enter new keys (press Enter to skip optional ones):"
$aws_id     = Read-SecurePlain "AWS_ACCESS_KEY_ID"
$aws_secret = Read-SecurePlain "AWS_SECRET_ACCESS_KEY"
$ibm_key    = Read-SecurePlain "IBM_API_KEY (optional)"
$zelle_contact = Read-Host "ZELLE_CONTACT (phone/email)"
$delivery_email = Read-Host "EMAIL_FOR_DELIVERY"

$envPath = Join-Path $PSScriptRoot ".env.reapsow"
$envContent = @"
PROJECT_NAME=StudentAthleteHandbook
ENVIRONMENT=production
AWS_ACCESS_KEY_ID=$aws_id
AWS_SECRET_ACCESS_KEY=$aws_secret
IBM_API_KEY=$ibm_key
ZELLE_CONTACT=$zelle_contact
ZELLE_EMAIL=$delivery_email
"@
$envContent | Out-File -FilePath $envPath -Encoding UTF8

if (Test-Path $OutDir) { Remove-Item -Recurse -Force $OutDir }
New-Item -ItemType Directory -Path $OutDir | Out-Null
Copy-Item $UploadedCsvPath -Destination $OutDir -ErrorAction SilentlyContinue

# Run Python generator if present
if (Test-Path $GeneratorPath) {
  Write-Host "Running generator..."
  & python $GeneratorPath --csv $UploadedCsvPath --out $OutDir
} else {
  Write-Warning "generate_affiliate_site.py not found."
}
Write-Host "Setup complete. Output in: $OutDir"
