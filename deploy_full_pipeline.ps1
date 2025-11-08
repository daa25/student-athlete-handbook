# ==========================================================
# deploy_full_pipeline.ps1
# Full auto-deploy for Student-Athlete Handbook → GitHub + Lovable.dev
# ==========================================================

# --- CONFIG ---
$repoName   = "student-athlete-handbook"
$githubUser = "daa25"
$repoURL    = "https://github.com/$githubUser/$repoName.git"
$localPath  = "C:\Users\Delbert A\OneDrive\Desktop\StudentAthleteAuto"
$outPath    = "$localPath\out-affiliate-site"
$logFile    = "$localPath\Logs\deploy_$(Get-Date -Format 'yyyyMMdd-HHmm').log"

# --- STEP 1: BUILD ---
Write-Host "`n[1/3] 🔨 Building site..." -ForegroundColor Yellow
Set-Location $localPath
chcp 65001 > $null
python generate_affiliate_site.py 2>&1 | Tee-Object -FilePath $logFile

if (-not (Test-Path "$outPath\index.html")) {
    Write-Host "❌ Build failed — index.html missing." -ForegroundColor Red
    exit 1
}

# --- STEP 2: GIT COMMIT & PUSH ---
Write-Host "`n[2/3] 📦 Committing to GitHub..." -ForegroundColor Yellow
Set-Location $localPath

git init
git checkout -B main
git remote remove origin 2>$null
git remote add origin $repoURL
git add -f .
$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm"
git commit -m "Auto build + deploy at $timestamp" 2>$null
git push -u origin main --force

# --- STEP 3: DEPLOY TO LOVABLE ---
Write-Host "`n[3/3] 🚀 Triggering Lovable.dev redeploy..." -ForegroundColor Yellow
$body = @{
    repo_url = $repoURL
    branch   = "main"
    path     = "out-affiliate-site"
} | ConvertTo-Json

try {
    $resp = Invoke-RestMethod `
        -Uri "https://api.lovable.dev/v1/deploy" `
        -Method POST `
        -ContentType "application/json" `
        -Body $body
    Write-Host "`n✅ Deployment triggered!" -ForegroundColor Green
    Write-Host "🌐 Opening live site..." -ForegroundColor Cyan
    Start-Process "https://studentathlete.lovable.dev"
}
catch {
    Write-Host "`n⚠️ Deployment request failed — open https://lovable.dev manually and redeploy from repo." -ForegroundColor Red
}

Write-Host "`n📝 Log saved to: $logFile`n"
pause
