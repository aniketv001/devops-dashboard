# Push to GitHub — Final Steps

The git repository is initialized and committed. Run these commands to push to GitHub.

## Step 1 — Create the GitHub repository

1. Go to: https://github.com/new
2. Repository name: `devops-dashboard`
3. Description: `End-to-End CI/CD Pipeline using Docker, Jenkins, Kubernetes, GitHub, and Docker Hub`
4. Visibility: **Public**
5. ❌ Do NOT check "Add a README file"
6. ❌ Do NOT add .gitignore or license
7. Click **Create repository**

## Step 2 — Push from your terminal

Open PowerShell in the project folder and run:

```powershell
# Replace YOUR_GITHUB_USERNAME with your actual GitHub username
git remote add origin https://github.com/YOUR_GITHUB_USERNAME/devops-dashboard.git
git push -u origin main
```

When prompted:
- Username: your GitHub username
- Password: your GitHub Personal Access Token (NOT your password)

## How to create a GitHub Personal Access Token (if needed)

1. GitHub → Settings → Developer settings → Personal access tokens → Tokens (classic)
2. Click **Generate new token (classic)**
3. Note: `devops-dashboard-push`
4. Expiration: 90 days
5. Scopes: check **repo** (full control)
6. Click **Generate token**
7. Copy the token — use it as your password when git prompts

## Step 3 — Verify

After push, go to: `https://github.com/YOUR_GITHUB_USERNAME/devops-dashboard`

You should see all 28 files including:
- `Dockerfile`
- `Jenkinsfile`
- `k8s/` folder
- `scripts/` folder
- `app/` folder
- `README.md`

## Step 4 — Add repository topics (optional but recommended)

On GitHub repo page → click the gear icon next to "About" → add topics:
```
devops ci-cd jenkins docker kubernetes nodejs expressjs minikube
docker-hub pipeline automation containerization portfolio-project
```

## Step 5 — Update k8s/deployment.yaml

Replace `YOUR_DOCKERHUB_USERNAME` with your Docker Hub username:
```powershell
# Edit the file
notepad k8s\deployment.yaml
# Find: YOUR_DOCKERHUB_USERNAME
# Replace with your actual Docker Hub username

# Commit and push the fix
git add k8s/deployment.yaml
git commit -m "fix: set dockerhub username in deployment manifest"
git push
```
