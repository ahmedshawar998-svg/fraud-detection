$ErrorActionPreference = 'Stop'

Write-Host "=============================================" -ForegroundColor Cyan
Write-Host "    Preparing Deployment Environment...      " -ForegroundColor Cyan
Write-Host "=============================================" -ForegroundColor Cyan

Write-Host "[1/4] Installing Railway CLI locally..." -ForegroundColor Yellow
cmd.exe /c "npm install @railway/cli --no-save"

Write-Host "`n[2/4] Logging into your account..." -ForegroundColor Yellow
Write-Host "A browser window will now open for you to log in." -ForegroundColor Green
Write-Host "Please log in there, then return to this screen." -ForegroundColor Green
cmd.exe /c "npx railway login"

Write-Host "`n[3/4] Initializing Railway project..." -ForegroundColor Yellow
cmd.exe /c "npx railway init"

Write-Host "`n[4/4] Deploying project..." -ForegroundColor Yellow
cmd.exe /c "npx railway up"

Write-Host "`n=============================================" -ForegroundColor Cyan
Write-Host "Deployment initiated! Check Railway dashboard for status." -ForegroundColor Green
Write-Host "=============================================" -ForegroundColor Cyan
