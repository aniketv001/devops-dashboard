# ═══════════════════════════════════════════════════════════════
# push-to-github.ps1
# Run this script ONCE to push the project to GitHub.
# Usage: .\push-to-github.ps1
# ═══════════════════════════════════════════════════════════════

Write-Host ""
Write-Host "╔══════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║     DevOps Dashboard — Push to GitHub            ║" -ForegroundColor Cyan
Write-Host "╚══════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

# ── Step 1: Get GitHub username ───────────────────────────────
$GITHUB_USERNAME = Read-Host "Enter your GitHub username"

if ([string]::IsNullOrWhiteSpace($GITHUB_USERNAME)) {
    Write-Host "❌ GitHub username cannot be empty." -ForegroundColor Red
    exit 1
}

# ── Step 2: Get GitHub email ──────────────────────────────────
$GITHUB_EMAIL = Read-Host "Enter your GitHub email address"

if ([string]::IsNullOrWhiteSpace($GITHUB_EMAIL)) {
    Write-Host "❌ Email cannot be empty." -ForegroundColor Red
    exit 1
}

# ── Step 3: Set git user config ───────────────────────────────
Write-Host ""
Write-Host "Setting git user config..." -ForegroundColor Yellow
git config user.name $GITHUB_USERNAME
git config user.email $GITHUB_EMAIL
Write-Host "✅ Git config set: $GITHUB_USERNAME <$GITHUB_EMAIL>" -ForegroundColor Green

# ── Step 4: Set remote origin ─────────────────────────────────
$REPO_URL = "https://github.com/$GITHUB_USERNAME/devops-dashboard.git"
Write-Host ""
Write-Host "Setting remote origin to: $REPO_URL" -ForegroundColor Yellow

$existingRemote = git remote 2>&1
if ($existingRemote -match "origin") {
    git remote set-url origin $REPO_URL
    Write-Host "✅ Remote origin updated" -ForegroundColor Green
} else {
    git remote add origin $REPO_URL
    Write-Host "✅ Remote origin added" -ForegroundColor Green
}

# ── Step 5: Instructions ──────────────────────────────────────
Write-Host ""
Write-Host "╔══════════════════════════════════════════════════╗" -ForegroundColor Yellow
Write-Host "║  BEFORE PUSHING — Create the GitHub repo first  ║" -ForegroundColor Yellow
Write-Host "╚══════════════════════════════════════════════════╝" -ForegroundColor Yellow
Write-Host ""
Write-Host "1. Open this URL in your browser:" -ForegroundColor White
Write-Host "   https://github.com/new" -ForegroundColor Cyan
Write-Host ""
Write-Host "2. Fill in:" -ForegroundColor White
Write-Host "   Repository name : devops-dashboard" -ForegroundColor Cyan
Write-Host "   Visibility       : Public" -ForegroundColor Cyan
Write-Host "   ❌ Do NOT initialize with README" -ForegroundColor Red
Write-Host ""
Write-Host "3. Click 'Create repository'" -ForegroundColor White
Write-Host ""

$ready = Read-Host "Have you created the GitHub repository? (yes/no)"

if ($ready -ne "yes" -and $ready -ne "y") {
    Write-Host ""
    Write-Host "Run this script again after creating the repository." -ForegroundColor Yellow
    Write-Host "Remote is already configured. Just run:" -ForegroundColor White
    Write-Host "  git push -u origin main" -ForegroundColor Cyan
    exit 0
}

# ── Step 6: Push ──────────────────────────────────────────────
Write-Host ""
Write-Host "Pushing to GitHub..." -ForegroundColor Yellow
Write-Host "(A browser window or credential prompt may appear)" -ForegroundColor Gray
Write-Host ""

git push -u origin main

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "╔══════════════════════════════════════════════════╗" -ForegroundColor Green
    Write-Host "║  ✅  Successfully pushed to GitHub!              ║" -ForegroundColor Green
    Write-Host "╚══════════════════════════════════════════════════╝" -ForegroundColor Green
    Write-Host ""
    Write-Host "Your repository: https://github.com/$GITHUB_USERNAME/devops-dashboard" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor White
    Write-Host "  1. Open README.md on GitHub for setup instructions" -ForegroundColor Gray
    Write-Host "  2. Follow SETUP.md to deploy with Jenkins + Kubernetes" -ForegroundColor Gray
    Write-Host "  3. Update k8s/deployment.yaml with your Docker Hub username" -ForegroundColor Gray
    Write-Host ""

    # Open the repo in browser
    Start-Process "https://github.com/$GITHUB_USERNAME/devops-dashboard"
} else {
    Write-Host ""
    Write-Host "❌ Push failed. Common fixes:" -ForegroundColor Red
    Write-Host ""
    Write-Host "  1. Make sure the GitHub repo exists:" -ForegroundColor Yellow
    Write-Host "     https://github.com/new" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "  2. Use a Personal Access Token as your password:" -ForegroundColor Yellow
    Write-Host "     GitHub → Settings → Developer settings → Personal access tokens" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "  3. Try pushing manually:" -ForegroundColor Yellow
    Write-Host "     git push -u origin main" -ForegroundColor Cyan
    Write-Host ""
}
