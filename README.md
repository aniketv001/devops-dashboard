# DevOps Dashboard — End-to-End CI/CD Pipeline

> Production-style CI/CD project using Docker, Jenkins, Kubernetes, GitHub, and Docker Hub.
> Portfolio-worthy · Resume-worthy · Interview-ready

---

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                     END-TO-END CI/CD PIPELINE ARCHITECTURE                  │
└─────────────────────────────────────────────────────────────────────────────┘

  ┌──────────┐     git push      ┌──────────────┐    webhook     ┌──────────────┐
  │          │ ───────────────►  │              │ ─────────────► │              │
  │Developer │                   │    GitHub    │                │   Jenkins    │
  │          │ ◄─────────────── │  Repository  │                │   Pipeline   │
  └──────────┘   PR / feedback   └──────────────┘                └──────┬───────┘
                                                                         │
                    ┌────────────────────────────────────────────────────┘
                    │
                    ▼
         ┌──────────────────────────────────────────────────────────────┐
         │                    JENKINS PIPELINE STAGES                    │
         │                                                               │
         │  [1]Checkout → [2]Install → [3]Test → [4]Build → [5]Docker  │
         │       → [6]Security → [7]Push → [8]K8s Deploy → [9]Verify   │
         │                    → [10]Smoke Test                           │
         └──────────────────────────────────────────────────────────────┘
                    │                              │
                    ▼                              ▼
         ┌──────────────────┐          ┌──────────────────────┐
         │                  │          │                       │
         │   Docker Hub     │          │   Kubernetes Cluster  │
         │   (Registry)     │          │   (Minikube)          │
         │                  │          │                       │
         │  ┌────────────┐  │          │  ┌─────────────────┐ │
         │  │ image:1.0.0│  │ ──────►  │  │   Namespace:    │ │
         │  │ image:latest│ │  pull    │  │     devops      │ │
         │  └────────────┘  │          │  │                 │ │
         └──────────────────┘          │  │  ┌───────────┐  │ │
                                       │  │  │  Pod 1    │  │ │
                                       │  │  │  Pod 2    │  │ │
                                       │  │  │  Pod 3    │  │ │
                                       │  │  └───────────┘  │ │
                                       │  │       │          │ │
                                       │  │  ┌────▼──────┐  │ │
                                       │  │  │  Service  │  │ │
                                       │  │  │ NodePort  │  │ │
                                       │  │  └────┬──────┘  │ │
                                       │  │       │          │ │
                                       │  │  ┌────▼──────┐  │ │
                                       │  │  │  Ingress  │  │ │
                                       │  │  └────┬──────┘  │ │
                                       │  └───────┼─────────┘ │
                                       └──────────┼────────────┘
                                                  │
                                                  ▼
                                         ┌─────────────────┐
                                         │    End User      │
                                         │  Browser/Client  │
                                         └─────────────────┘
```

---

## Project Overview

This project demonstrates a complete, production-style DevOps workflow. A developer pushes code to GitHub, a webhook triggers Jenkins, which builds and tests the application, packages it into a Docker image, pushes it to Docker Hub, and deploys it to a Kubernetes cluster with zero-downtime rolling updates.

## Technology Stack

| Layer | Technology |
|---|---|
| Frontend | HTML5, CSS3, JavaScript (ES6+) |
| Backend | Node.js 18, Express.js 4 |
| Testing | Jest, Supertest |
| Containerization | Docker (multi-stage build) |
| Registry | Docker Hub |
| CI/CD | Jenkins (Declarative Pipeline) |
| Orchestration | Kubernetes, Minikube |
| Ingress | Nginx Ingress Controller |
| Version Control | Git, GitHub |

## Project Structure

```
devops-dashboard/
├── app/
│   ├── server.js              # Express app entry point
│   ├── package.json           # Dependencies & scripts
│   ├── routes/
│   │   └── api.js             # All API endpoints
│   ├── public/
│   │   ├── index.html         # Dashboard UI
│   │   ├── style.css          # Dark theme styles
│   │   └── app.js             # Frontend JS
│   └── tests/
│       └── health.test.js     # Jest test suite
├── Dockerfile                 # Multi-stage production build
├── .dockerignore
├── Jenkinsfile                # 10-stage declarative pipeline
├── .gitignore
├── k8s/
│   ├── namespace.yaml         # devops namespace
│   ├── deployment.yaml        # 3 replicas, rolling update
│   ├── service.yaml           # NodePort :30080
│   ├── ingress.yaml           # Nginx ingress
│   └── configmap.yaml         # App configuration
├── scripts/
│   ├── deploy.sh              # Manual deploy script
│   ├── rollback.sh            # Rollback to previous version
│   └── verify.sh              # Post-deploy health checks
└── README.md
```

---

## PART 1 — Local Development Setup

### Prerequisites

Install these tools before starting:

```bash
# 1. Node.js 18+
# Download from: https://nodejs.org/

# 2. Docker Desktop
# Download from: https://www.docker.com/products/docker-desktop/

# 3. Minikube
# Windows (PowerShell as Admin):
winget install Kubernetes.minikube

# 4. kubectl
winget install Kubernetes.kubectl

# 5. Git
winget install Git.Git
```

### Run Locally (No Docker)

```bash
cd devops-dashboard/app
npm install
npm start
# Open: http://localhost:3000
```

### Run Tests

```bash
cd devops-dashboard/app
npm test
```

---

## PART 2 — Docker Setup

### Build the Image

```bash
# From project root (where Dockerfile lives)
docker build -t devops-dashboard:1.0.0 .

# With build args (simulates Jenkins)
docker build \
  --build-arg APP_VERSION=1.0.0 \
  --build-arg BUILD_NUMBER=42 \
  -t devops-dashboard:1.0.0 .
```

### Run the Container

```bash
docker run -d \
  --name devops-dashboard \
  -p 3000:3000 \
  -e NODE_ENV=production \
  -e APP_VERSION=1.0.0 \
  -e BUILD_NUMBER=42 \
  devops-dashboard:1.0.0
```

### Useful Docker Commands

```bash
docker images                          # List images
docker ps                              # Running containers
docker ps -a                           # All containers
docker logs devops-dashboard           # View logs
docker logs -f devops-dashboard        # Follow logs
docker inspect devops-dashboard        # Full container details
docker exec -it devops-dashboard sh    # Shell into container
docker stop devops-dashboard           # Stop container
docker rm devops-dashboard             # Remove container
docker rmi devops-dashboard:1.0.0      # Remove image
docker system prune -f                 # Clean up unused resources
```

### Test the Container

```bash
curl http://localhost:3000/health
curl http://localhost:3000/api/info
curl http://localhost:3000/api/version
```

---

## PART 3 — GitHub Setup

### Create Repository

1. Go to https://github.com/new
2. Repository name: `devops-dashboard`
3. Visibility: Public
4. Do NOT initialize with README (we have one)
5. Click "Create repository"

### Push Code to GitHub

```bash
# Initialize git in project root
cd devops-dashboard
git init
git add .
git commit -m "feat: initial devops dashboard project"

# Add remote (replace YOUR_USERNAME)
git remote add origin https://github.com/YOUR_USERNAME/devops-dashboard.git

# Push to main branch
git branch -M main
git push -u origin main
```

### Feature Branch Workflow

```bash
# Create feature branch
git checkout -b feature/add-metrics-endpoint

# Make changes, then commit
git add .
git commit -m "feat: add /api/metrics endpoint"

# Push feature branch
git push -u origin feature/add-metrics-endpoint

# Create Pull Request on GitHub UI, then merge to main
# After merge, clean up
git checkout main
git pull origin main
git branch -d feature/add-metrics-endpoint
```

### Tagging a Release

```bash
git tag -a v1.0.0 -m "Release version 1.0.0"
git push origin v1.0.0

# List tags
git tag -l
```

---

## PART 4 — Docker Hub Setup

### Create Docker Hub Repository

1. Go to https://hub.docker.com
2. Sign in or create account
3. Click "Create Repository"
4. Name: `devops-dashboard`
5. Visibility: Public
6. Click "Create"

### Create Access Token

1. Docker Hub → Account Settings → Security
2. Click "New Access Token"
3. Description: `jenkins-cicd`
4. Permissions: Read & Write
5. Copy the token (shown only once)

### Push Image to Docker Hub

```bash
# Login
docker login -u YOUR_DOCKERHUB_USERNAME

# Tag image
docker tag devops-dashboard:1.0.0 YOUR_DOCKERHUB_USERNAME/devops-dashboard:1.0.0
docker tag devops-dashboard:1.0.0 YOUR_DOCKERHUB_USERNAME/devops-dashboard:latest

# Push
docker push YOUR_DOCKERHUB_USERNAME/devops-dashboard:1.0.0
docker push YOUR_DOCKERHUB_USERNAME/devops-dashboard:latest
```

---

## PART 5 — Jenkins Setup (Dockerized)

### Run Jenkins in Docker

```bash
# Create a persistent volume for Jenkins data
docker volume create jenkins-data

# Run Jenkins container
docker run -d \
  --name jenkins \
  --restart=unless-stopped \
  -p 8080:8080 \
  -p 50000:50000 \
  -v jenkins-data:/var/jenkins_home \
  -v /var/run/docker.sock:/var/run/docker.sock \
  jenkins/jenkins:lts-jdk17

# Get initial admin password
docker exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword
```

### Jenkins Initial Setup

1. Open http://localhost:8080
2. Enter the initial admin password
3. Click "Install suggested plugins"
4. Create admin user
5. Set Jenkins URL to `http://localhost:8080`

### Install Required Plugins

Go to: Manage Jenkins → Plugins → Available plugins

Install these plugins:
- **Docker Pipeline** — Docker build/push in pipelines
- **Docker Commons** — Shared Docker utilities
- **GitHub Integration** — GitHub webhook support
- **GitHub Branch Source** — Multibranch pipelines
- **Pipeline: Stage View** — Visual pipeline stages
- **AnsiColor** — Colored console output
- **Workspace Cleanup** — Clean workspace post-build
- **Credentials Binding** — Inject credentials into pipelines

### Add Docker Hub Credentials

1. Manage Jenkins → Credentials → System → Global credentials
2. Click "Add Credentials"
3. Kind: **Username with password**
4. Username: your Docker Hub username
5. Password: your Docker Hub access token
6. ID: `dockerhub-credentials`  ← must match Jenkinsfile exactly
7. Description: `Docker Hub Access Token`
8. Click "Create"

### Fix Docker Socket Permissions (Linux/Mac)

```bash
# Allow Jenkins container to use Docker
docker exec -u root jenkins chmod 666 /var/run/docker.sock
# OR add jenkins user to docker group
docker exec -u root jenkins usermod -aG docker jenkins
docker restart jenkins
```

### Create Jenkins Pipeline Job

1. Jenkins Dashboard → New Item
2. Name: `devops-dashboard`
3. Type: **Pipeline**
4. Click OK
5. Under "Pipeline" section:
   - Definition: **Pipeline script from SCM**
   - SCM: **Git**
   - Repository URL: `https://github.com/YOUR_USERNAME/devops-dashboard.git`
   - Branch: `*/main`
   - Script Path: `Jenkinsfile`
6. Click Save

### Configure GitHub Webhook

1. GitHub repo → Settings → Webhooks → Add webhook
2. Payload URL: `http://YOUR_JENKINS_IP:8080/github-webhook/`
3. Content type: `application/json`
4. Events: **Just the push event**
5. Click "Add webhook"

> For local Jenkins, use ngrok to expose it:
> `ngrok http 8080` then use the ngrok URL as webhook payload URL.

---

## PART 6 — Kubernetes Setup (Minikube)

### Start Minikube

```bash
# Start with enough resources
minikube start --cpus=2 --memory=4096 --driver=docker

# Verify cluster is running
minikube status
kubectl cluster-info
kubectl get nodes
```

### Enable Ingress Addon

```bash
minikube addons enable ingress
minikube addons enable ingress-dns

# Verify ingress controller is running
kubectl get pods -n ingress-nginx
```

### Deploy the Application

```bash
# Update deployment.yaml: replace YOUR_DOCKERHUB_USERNAME with your actual username
# Then apply all manifests:

kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/configmap.yaml  -n devops
kubectl apply -f k8s/deployment.yaml -n devops
kubectl apply -f k8s/service.yaml    -n devops
kubectl apply -f k8s/ingress.yaml    -n devops
```

### Verify Deployment

```bash
# Check all resources
kubectl get all -n devops

# Check pods
kubectl get pods -n devops -w

# Check deployment
kubectl get deployment devops-dashboard -n devops

# Check service
kubectl get service devops-dashboard -n devops

# View pod logs
kubectl logs -l app=devops-dashboard -n devops --tail=50

# Describe a pod (for troubleshooting)
kubectl describe pod -l app=devops-dashboard -n devops
```

### Access the Application

```bash
# Get Minikube IP
minikube ip

# Access via NodePort (replace MINIKUBE_IP)
curl http://$(minikube ip):30080/health

# OR use minikube service command
minikube service devops-dashboard -n devops

# OR use port-forward
kubectl port-forward service/devops-dashboard 8888:80 -n devops
# Then open: http://localhost:8888
```

### Add Ingress Host (Optional)

```bash
# Add to /etc/hosts (Linux/Mac) or C:\Windows\System32\drivers\etc\hosts (Windows)
echo "$(minikube ip) devops-dashboard.local" | sudo tee -a /etc/hosts

# Then access: http://devops-dashboard.local
```

### Kubernetes Useful Commands

```bash
# Scale deployment
kubectl scale deployment devops-dashboard --replicas=5 -n devops

# Rolling update (update image)
kubectl set image deployment/devops-dashboard \
  devops-dashboard=YOUR_USER/devops-dashboard:1.0.1 -n devops

# Watch rollout
kubectl rollout status deployment/devops-dashboard -n devops

# Rollout history
kubectl rollout history deployment/devops-dashboard -n devops

# Rollback
kubectl rollout undo deployment/devops-dashboard -n devops

# Delete all resources
kubectl delete -f k8s/ -n devops
```

---

## PART 7 — Troubleshooting

### Docker Issues

**Problem: `permission denied while trying to connect to the Docker daemon socket`**
```bash
# Add your user to docker group
sudo usermod -aG docker $USER
newgrp docker
# OR
sudo chmod 666 /var/run/docker.sock
```

**Problem: `docker: command not found` in Jenkins**
```bash
# Mount Docker socket when running Jenkins container
docker run -v /var/run/docker.sock:/var/run/docker.sock ...
# Install Docker CLI inside Jenkins container
docker exec -u root jenkins apt-get install -y docker.io
```

**Problem: Docker build fails with `npm test` error**
```bash
# Run tests locally first to identify the issue
cd app && npm test
# Check test output, fix failing tests, then rebuild
```

### Jenkins Issues

**Problem: Jenkins won't start**
```bash
docker logs jenkins
# Common fix: port 8080 already in use
docker run -p 9090:8080 ...  # use different port
```

**Problem: Pipeline fails at Docker push — `unauthorized`**
```bash
# Verify credential ID matches exactly: dockerhub-credentials
# Re-create the credential in Jenkins
# Test login manually: docker login -u YOUR_USER
```

**Problem: GitHub webhook not triggering Jenkins**
```bash
# Check webhook delivery in GitHub: Settings → Webhooks → Recent Deliveries
# Ensure Jenkins URL is publicly accessible (use ngrok for local)
# Check Jenkins: Manage Jenkins → Configure System → GitHub → Test connection
```

### Kubernetes Issues

**Problem: `ImagePullBackOff`**
```bash
kubectl describe pod POD_NAME -n devops
# Causes: wrong image name, private image without pull secret, Docker Hub rate limit
# Fix: verify image name in deployment.yaml matches Docker Hub exactly
kubectl set image deployment/devops-dashboard devops-dashboard=CORRECT_IMAGE -n devops
```

**Problem: `CrashLoopBackOff`**
```bash
kubectl logs POD_NAME -n devops --previous
# App is crashing on startup — check logs for error
# Common: missing env var, port conflict, app bug
```

**Problem: Pods stuck in `Pending`**
```bash
kubectl describe pod POD_NAME -n devops
# Causes: insufficient resources, node selector mismatch
# Fix for Minikube: minikube start --cpus=2 --memory=4096
```

**Problem: `Failed rollout` — deployment not progressing**
```bash
kubectl rollout status deployment/devops-dashboard -n devops
kubectl describe deployment devops-dashboard -n devops
# Rollback immediately:
kubectl rollout undo deployment/devops-dashboard -n devops
```

**Problem: NodePort not accessible**
```bash
minikube service devops-dashboard -n devops --url
# Minikube on Docker driver requires tunnel:
minikube tunnel
```

**Problem: Ingress returns 404**
```bash
kubectl get ingress -n devops
kubectl describe ingress devops-dashboard -n devops
# Ensure ingress addon is enabled:
minikube addons enable ingress
# Ensure host is in /etc/hosts
```

**Problem: Minikube won't start**
```bash
minikube delete
minikube start --driver=docker --cpus=2 --memory=4096
# If Docker driver fails, try:
minikube start --driver=virtualbox
```

---

## PART 8 — Testing

### Manual API Testing

```bash
BASE_URL="http://$(minikube ip):30080"

# Test all endpoints
curl -s $BASE_URL/health        | python3 -m json.tool
curl -s $BASE_URL/api/info      | python3 -m json.tool
curl -s $BASE_URL/api/version   | python3 -m json.tool
curl -s $BASE_URL/api/metrics   | python3 -m json.tool

# Verify health status is UP
curl -s $BASE_URL/health | grep -q '"status":"UP"' && echo "PASS" || echo "FAIL"
```

### Run Verification Script

```bash
chmod +x scripts/verify.sh
./scripts/verify.sh
```

### Test Rolling Update

```bash
# Push a new image tag
docker build -t YOUR_USER/devops-dashboard:1.0.1 .
docker push YOUR_USER/devops-dashboard:1.0.1

# Update deployment
kubectl set image deployment/devops-dashboard \
  devops-dashboard=YOUR_USER/devops-dashboard:1.0.1 -n devops

# Watch rolling update in real time
kubectl rollout status deployment/devops-dashboard -n devops -w
kubectl get pods -n devops -w
```

### Test Rollback

```bash
# Trigger a rollback
./scripts/rollback.sh

# Verify rollback succeeded
kubectl rollout history deployment/devops-dashboard -n devops
kubectl get pods -n devops
```

### Test Pipeline End-to-End

```bash
# Make a small code change
echo "// pipeline test $(date)" >> app/public/app.js
git add .
git commit -m "test: trigger pipeline"
git push origin main

# Watch Jenkins: http://localhost:8080/job/devops-dashboard/
# Pipeline should auto-trigger via webhook
```

---

## PART 9 — Final Deployment Checklist

```
PRE-DEPLOYMENT
[ ] Node.js 18+ installed
[ ] Docker Desktop running
[ ] Minikube running (minikube status)
[ ] kubectl configured (kubectl cluster-info)
[ ] Jenkins running (http://localhost:8080)
[ ] Docker Hub account created
[ ] GitHub repository created

CONFIGURATION
[ ] Dockerfile updated with correct app path
[ ] k8s/deployment.yaml: YOUR_DOCKERHUB_USERNAME replaced
[ ] Jenkins credential created: dockerhub-credentials
[ ] GitHub webhook configured pointing to Jenkins
[ ] Jenkinsfile DOCKERHUB_USER matches your username

DEPLOYMENT
[ ] kubectl apply -f k8s/namespace.yaml
[ ] kubectl apply -f k8s/ -n devops
[ ] kubectl get pods -n devops (all Running)
[ ] curl http://$(minikube ip):30080/health → {"status":"UP"}
[ ] Jenkins pipeline runs successfully end-to-end
[ ] Docker Hub shows pushed image

POST-DEPLOYMENT
[ ] ./scripts/verify.sh exits 0
[ ] Dashboard UI loads in browser
[ ] All 5 API endpoints return 200
[ ] Rolling update tested
[ ] Rollback tested
```

---

## Future Improvements

- Add Prometheus + Grafana monitoring stack
- Implement SonarQube code quality gate in pipeline
- Add Trivy container vulnerability scanning
- Configure Slack/email notifications in Jenkins
- Add Helm chart for Kubernetes deployment
- Implement blue-green deployment strategy
- Add ArgoCD for GitOps-style continuous delivery
- Configure horizontal pod autoscaler (HPA)
- Add TLS/HTTPS with cert-manager
- Implement multi-environment pipeline (dev/staging/prod)
