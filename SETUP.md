# SETUP GUIDE — Run the Full CI/CD Pipeline in 5–6 Hours

This guide walks you through every step from zero to a live Kubernetes deployment
with a fully automated Jenkins pipeline. Follow in order.

---

## PHASE 1 — Prerequisites (15 min)

### 1.1 Install Required Tools

**Windows (run PowerShell as Administrator):**
```powershell
# Install winget if not present (comes with Windows 11 / App Installer)
# Then install tools:

winget install Git.Git
winget install OpenJS.NodeJS.LTS
winget install Docker.DockerDesktop
winget install Kubernetes.minikube
winget install Kubernetes.kubectl

# Restart terminal after installs
```

**Verify installs:**
```powershell
git --version        # git version 2.x.x
node --version       # v18.x.x or higher
npm --version        # 9.x.x or higher
docker --version     # Docker version 24.x.x
minikube version     # minikube version: v1.x.x
kubectl version --client  # Client Version: v1.x.x
```

### 1.2 Start Docker Desktop
- Open Docker Desktop and wait until it shows "Engine running"
- Settings → Resources → set at least 4GB RAM, 2 CPUs

---

## PHASE 2 — Run the App Locally (10 min)

### 2.1 Install dependencies and run tests
```powershell
cd app
npm install
npm test
# Expected: 16 tests passed
```

### 2.2 Start the app
```powershell
# Still inside the app/ directory
npm start
```

### 2.3 Test the endpoints
Open a new terminal:
```powershell
curl http://localhost:3000/health
# {"status":"UP","timestamp":"...","uptime":5,"environment":"development"}

curl http://localhost:3000/api/version
# {"version":"1.0.0","buildNumber":"local",...}

curl http://localhost:3000/api/info
# Full JSON with build, system, deployment info
```

Open browser: **http://localhost:3000** — you should see the dashboard UI.

Press `Ctrl+C` to stop the server.

---

## PHASE 3 — Docker Setup (20 min)

### 3.1 Build the Docker image
```powershell
# From project root (devops-dashboard/)
docker build -t devops-dashboard:1.0.0 .

# Watch the output — Stage 1 runs tests, Stage 2 builds production image
# Build takes 2-4 minutes on first run (downloads base image)
```

### 3.2 Run the container
```powershell
docker run -d `
  --name devops-dashboard `
  -p 3000:3000 `
  -e NODE_ENV=production `
  -e APP_VERSION=1.0.0 `
  -e BUILD_NUMBER=1 `
  -e GIT_BRANCH=main `
  -e GIT_COMMIT=abc1234 `
  devops-dashboard:1.0.0
```

### 3.3 Verify the container
```powershell
docker ps                          # should show devops-dashboard running
docker logs devops-dashboard       # should show startup banner
curl http://localhost:3000/health  # {"status":"UP"}
```

### 3.4 Check container health
```powershell
docker inspect devops-dashboard --format='{{.State.Health.Status}}'
# After ~30s: "healthy"
```

### 3.5 Stop and remove
```powershell
docker stop devops-dashboard
docker rm devops-dashboard
```

### 3.6 Run with Docker Compose (easier)
```powershell
# From project root
docker compose up -d
docker compose logs -f
# Open http://localhost:3000
docker compose down
```

---

## PHASE 4 — GitHub Setup (15 min)

### 4.1 Create GitHub repository
1. Go to https://github.com/new
2. Repository name: `devops-dashboard`
3. Visibility: **Public**
4. Do NOT check "Add a README file"
5. Click **Create repository**

### 4.2 Push code to GitHub
```powershell
# From project root (devops-dashboard/)
git init
git add .
git commit -m "feat: initial devops dashboard project"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/devops-dashboard.git
git push -u origin main
```

Replace `YOUR_USERNAME` with your actual GitHub username.

### 4.3 Verify
Go to `https://github.com/YOUR_USERNAME/devops-dashboard` — all files should be visible.

---

## PHASE 5 — Docker Hub Setup (10 min)

### 5.1 Create Docker Hub account
Go to https://hub.docker.com and sign up (free).

### 5.2 Create repository
1. Click **Create Repository**
2. Name: `devops-dashboard`
3. Visibility: **Public**
4. Click **Create**

### 5.3 Create access token
1. Click your avatar → **Account Settings**
2. Click **Security** → **New Access Token**
3. Description: `jenkins-cicd`
4. Access permissions: **Read, Write, Delete**
5. Click **Generate**
6. **Copy the token now** — it won't be shown again

### 5.4 Test login
```powershell
docker login -u YOUR_DOCKERHUB_USERNAME
# Enter your access token as the password
```

### 5.5 Push your first image manually
```powershell
docker build -t YOUR_DOCKERHUB_USERNAME/devops-dashboard:1.0.0 .
docker push YOUR_DOCKERHUB_USERNAME/devops-dashboard:1.0.0
docker push YOUR_DOCKERHUB_USERNAME/devops-dashboard:latest
```

---

## PHASE 6 — Update Kubernetes Manifest (2 min)

Open `k8s/deployment.yaml` and replace `YOUR_DOCKERHUB_USERNAME` with your actual Docker Hub username:

```yaml
# Line ~55 in k8s/deployment.yaml
image: YOUR_DOCKERHUB_USERNAME/devops-dashboard:latest
# Change to:
image: youractualusername/devops-dashboard:latest
```

Commit and push:
```powershell
git add k8s/deployment.yaml
git commit -m "fix: set actual dockerhub username in deployment"
git push
```

---

## PHASE 7 — Kubernetes Setup with Minikube (20 min)

### 7.1 Start Minikube
```powershell
minikube start --cpus=2 --memory=4096 --driver=docker
# Takes 3-5 minutes on first run

minikube status
# Expected:
# minikube: Running
# cluster: Running
# kubectl: Correctly Configured
```

### 7.2 Enable Ingress addon
```powershell
minikube addons enable ingress
# Wait ~2 minutes for ingress controller to start

kubectl get pods -n ingress-nginx
# Wait until STATUS = Running
```

### 7.3 Deploy the application
```powershell
# From project root
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/configmap.yaml  -n devops
kubectl apply -f k8s/deployment.yaml -n devops
kubectl apply -f k8s/service.yaml    -n devops
kubectl apply -f k8s/ingress.yaml    -n devops
```

### 7.4 Watch pods start
```powershell
kubectl get pods -n devops -w
# Wait until all 3 pods show STATUS = Running
# Press Ctrl+C when done watching
```

### 7.5 Access the application
```powershell
# Get Minikube IP
minikube ip
# Example output: 192.168.49.2

# Access via NodePort
curl http://$(minikube ip):30080/health
# {"status":"UP",...}

# Open in browser
Start-Process "http://$(minikube ip):30080"
```

### 7.6 Run verification script
```powershell
# On Windows, run with Git Bash or WSL:
bash scripts/verify.sh

# Or test manually:
$IP = minikube ip
curl "http://${IP}:30080/health"
curl "http://${IP}:30080/api/info"
curl "http://${IP}:30080/api/version"
```

---

## PHASE 8 — Jenkins Setup (45 min)

### 8.1 Start Jenkins
```powershell
# From project root
docker compose -f docker-compose.jenkins.yml up -d

# Wait ~60 seconds for Jenkins to start
docker compose -f docker-compose.jenkins.yml logs -f jenkins
# Wait until you see: "Jenkins is fully up and running"
# Press Ctrl+C
```

### 8.2 Get initial admin password
```powershell
docker exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword
# Copy the 32-character password
```

### 8.3 Complete Jenkins setup
1. Open **http://localhost:8080**
2. Paste the initial admin password
3. Click **Install suggested plugins** — wait ~5 minutes
4. Create admin user:
   - Username: `admin`
   - Password: `admin123` (or your choice)
   - Full name: `Admin`
   - Email: `admin@example.com`
5. Jenkins URL: `http://localhost:8080` → click **Save and Finish**

### 8.4 Install additional plugins
Go to: **Manage Jenkins → Plugins → Available plugins**

Search and install (check the box, then click Install):
- `Docker Pipeline`
- `Docker Commons Plugin`
- `GitHub Integration Plugin`
- `Pipeline: Stage View`
- `AnsiColor`
- `Workspace Cleanup`

Click **Restart Jenkins when installation is complete**.

### 8.5 Fix Docker permissions in Jenkins container
```powershell
docker exec -u root jenkins chmod 666 /var/run/docker.sock
```

### 8.6 Install kubectl inside Jenkins
```powershell
docker exec -u root jenkins bash -c "curl -LO https://dl.k8s.io/release/v1.28.0/bin/linux/amd64/kubectl && chmod +x kubectl && mv kubectl /usr/local/bin/"
```

### 8.7 Copy kubeconfig to Jenkins
```powershell
# Get your kubeconfig
kubectl config view --raw > kubeconfig.yaml

# Copy to Jenkins container
docker cp kubeconfig.yaml jenkins:/var/jenkins_home/.kube/config

# Set permissions
docker exec -u root jenkins bash -c "mkdir -p /var/jenkins_home/.kube && chown -R jenkins:jenkins /var/jenkins_home/.kube"
```

### 8.8 Add Docker Hub credentials
1. **Manage Jenkins → Credentials → System → Global credentials (unrestricted)**
2. Click **Add Credentials**
3. Fill in:
   - Kind: `Username with password`
   - Scope: `Global`
   - Username: `YOUR_DOCKERHUB_USERNAME`
   - Password: `YOUR_DOCKERHUB_ACCESS_TOKEN`
   - ID: `dockerhub-credentials`  ← **must be exactly this**
   - Description: `Docker Hub Access Token`
4. Click **Create**

### 8.9 Create the Pipeline job
1. Jenkins Dashboard → **New Item**
2. Name: `devops-dashboard`
3. Type: **Pipeline**
4. Click **OK**
5. Under **Build Triggers**: check **GitHub hook trigger for GITScm polling**
6. Under **Pipeline**:
   - Definition: `Pipeline script from SCM`
   - SCM: `Git`
   - Repository URL: `https://github.com/YOUR_USERNAME/devops-dashboard.git`
   - Branch Specifier: `*/main`
   - Script Path: `Jenkinsfile`
7. Click **Save**

### 8.10 Run the pipeline manually (first time)
1. Click **Build Now**
2. Click the build number → **Console Output**
3. Watch all 10 stages execute

---

## PHASE 9 — GitHub Webhook (15 min)

This makes Jenkins trigger automatically on every `git push`.

### 9.1 Expose Jenkins publicly (for local setup)

Install ngrok: https://ngrok.com/download

```powershell
# Start ngrok tunnel
ngrok http 8080
# Copy the https URL, e.g.: https://abc123.ngrok.io
```

### 9.2 Configure webhook in GitHub
1. Go to your GitHub repo → **Settings → Webhooks → Add webhook**
2. Fill in:
   - Payload URL: `https://abc123.ngrok.io/github-webhook/`
   - Content type: `application/json`
   - Secret: (leave empty for now)
   - Events: **Just the push event**
3. Click **Add webhook**
4. GitHub will send a test ping — check the green checkmark

### 9.3 Test the full pipeline
```powershell
# Make a small change
echo "// pipeline trigger test" >> app/public/app.js
git add .
git commit -m "test: trigger full CI/CD pipeline"
git push origin main
```

Watch Jenkins at **http://localhost:8080/job/devops-dashboard/** — the pipeline should start within seconds.

---

## PHASE 10 — Verify End-to-End (10 min)

After the pipeline completes successfully:

```powershell
# Check Kubernetes deployment was updated
kubectl get deployment devops-dashboard -n devops
kubectl get pods -n devops

# Check the new image is running
kubectl describe deployment devops-dashboard -n devops | Select-String "Image"

# Test the live application
$IP = minikube ip
curl "http://${IP}:30080/health"
curl "http://${IP}:30080/api/version"
curl "http://${IP}:30080/api/info"

# Open dashboard in browser
Start-Process "http://${IP}:30080"
```

### Expected pipeline output:
```
Stage 1: Checkout          ✅
Stage 2: Install Deps      ✅
Stage 3: Run Tests         ✅  (16 tests passed)
Stage 4: Build App         ✅
Stage 5: Docker Build      ✅
Stage 6: Security Check    ✅  (non-root user confirmed)
Stage 7: Push to Hub       ✅  (image pushed to Docker Hub)
Stage 8: K8s Deploy        ✅  (rolling update started)
Stage 9: Verify Rollout    ✅  (3/3 replicas available)
Stage 10: Smoke Test       ✅  (health check passed)
```

---

## PHASE 11 — Test Rollback (10 min)

### Trigger a rollback manually
```powershell
# View rollout history
kubectl rollout history deployment/devops-dashboard -n devops

# Rollback to previous version
kubectl rollout undo deployment/devops-dashboard -n devops

# Watch rollback
kubectl rollout status deployment/devops-dashboard -n devops

# Verify
curl "http://$(minikube ip):30080/health"
```

### Or use the rollback script (Git Bash / WSL)
```bash
bash scripts/rollback.sh
```

---

## Quick Reference — Most Used Commands

```powershell
# ── App ──────────────────────────────────────────────────────
npm start                                    # run locally
npm test                                     # run tests

# ── Docker ───────────────────────────────────────────────────
docker compose up -d                         # start with compose
docker compose down                          # stop
docker logs devops-dashboard -f              # follow logs
docker exec -it devops-dashboard sh          # shell into container

# ── Kubernetes ───────────────────────────────────────────────
kubectl get all -n devops                    # all resources
kubectl get pods -n devops -w               # watch pods
kubectl logs -l app=devops-dashboard -n devops --tail=50
kubectl rollout status deployment/devops-dashboard -n devops
kubectl rollout undo deployment/devops-dashboard -n devops
minikube service devops-dashboard -n devops  # open in browser

# ── Jenkins ──────────────────────────────────────────────────
docker compose -f docker-compose.jenkins.yml up -d
docker compose -f docker-compose.jenkins.yml down
docker exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword
```

---

## Troubleshooting Quick Fixes

| Problem | Fix |
|---|---|
| `docker: permission denied` | `sudo chmod 666 /var/run/docker.sock` |
| Jenkins can't run docker | `docker exec -u root jenkins chmod 666 /var/run/docker.sock` |
| `ImagePullBackOff` | Check image name in `k8s/deployment.yaml` matches Docker Hub |
| `CrashLoopBackOff` | `kubectl logs POD_NAME -n devops --previous` |
| Pods stuck `Pending` | `minikube start --cpus=2 --memory=4096` |
| Webhook not triggering | Check ngrok is running; verify payload URL ends with `/github-webhook/` |
| `kubectl: command not found` in Jenkins | Re-run Phase 8.6 |
| Minikube won't start | `minikube delete && minikube start --driver=docker` |
