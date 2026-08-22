$ErrorActionPreference = 'Stop'

Write-Host "=============================================" -ForegroundColor Cyan
Write-Host "    Preparing GitHub Push for Render...      " -ForegroundColor Cyan
Write-Host "=============================================" -ForegroundColor Cyan

# Install Git if not installed
if (-not (Get-Command "git" -ErrorAction SilentlyContinue)) {
    Write-Host "`n[1/4] Installing Git in the background (might take a minute)..." -ForegroundColor Yellow
    winget install --id Git.Git -e --source winget --accept-package-agreements --accept-source-agreements --silent
    $env:Path += ";C:\Program Files\Git\cmd"
} else {
    Write-Host "`n[1/4] Git is already installed, skipping." -ForegroundColor Green
}

# Install GitHub CLI if not installed
if (-not (Get-Command "gh" -ErrorAction SilentlyContinue)) {
    Write-Host "`n[2/4] Installing GitHub CLI..." -ForegroundColor Yellow
    winget install --id GitHub.cli -e --source winget --accept-package-agreements --accept-source-agreements --silent
    $env:Path += ";C:\Program Files\GitHub CLI"
} else {
    Write-Host "`n[2/4] GitHub CLI is already installed, skipping." -ForegroundColor Green
}

# Authenticate GitHub CLI
Write-Host "`n[3/4] Logging into GitHub..." -ForegroundColor Yellow
Write-Host "A browser window will open. Please log in to GitHub and authorize." -ForegroundColor Green
cmd.exe /c "gh auth login -w -h github.com -p https"

# Initialize and push to GitHub
Write-Host "`n[4/4] Creating new repository and pushing code..." -ForegroundColor Yellow
# Ignore node_modules
if (-not (Test-Path ".gitignore")) {
    Set-Content -Path ".gitignore" -Value "node_modules/`ndist/`n.env`n" -Encoding UTF8
}

git config --global init.defaultBranch main
git init
git add .
git commit -m "Initial commit for Render deployment"

# Create public repo and push
Write-Host "Creating a new repository named 'fraud-detection-platform' in your account..." -ForegroundColor Yellow
cmd.exe /c "gh repo create fraud-detection-platform --public --source=. --remote=origin --push"

Write-Host "`n=============================================" -ForegroundColor Cyan
Write-Host "Code successfully pushed to GitHub! 🎉" -ForegroundColor Green
Write-Host "Now go to Render.com, click New Blueprint, and select this repository!" -ForegroundColor Green
Write-Host "=============================================" -ForegroundColor Cyan
