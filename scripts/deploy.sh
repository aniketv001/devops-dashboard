#!/bin/bash
# ═══════════════════════════════════════════════════════════════
# deploy.sh — Deploy DevOps Dashboard to Kubernetes
# Usage: ./scripts/deploy.sh [IMAGE_TAG]
# ═══════════════════════════════════════════════════════════════

set -euo pipefail

# ── Colors ────────────────────────────────────────────────────
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; CYAN='\033[0;36m'; NC='\033[0m'

log()     { echo -e "${CYAN}[$(date '+%H:%M:%S')] $*${NC}"; }
success() { echo -e "${GREEN}[$(date '+%H:%M:%S')] ✅ $*${NC}"; }
warn()    { echo -e "${YELLOW}[$(date '+%H:%M:%S')] ⚠️  $*${NC}"; }
error()   { echo -e "${RED}[$(date '+%H:%M:%S')] ❌ $*${NC}"; exit 1; }

# ── Configuration ─────────────────────────────────────────────
NAMESPACE="${K8S_NAMESPACE:-devops}"
DEPLOYMENT="${K8S_DEPLOYMENT:-devops-dashboard}"
IMAGE_TAG="${1:-latest}"
DOCKERHUB_USER="${DOCKERHUB_USER:-yourusername}"
IMAGE="${DOCKERHUB_USER}/devops-dashboard:${IMAGE_TAG}"
TIMEOUT="${DEPLOY_TIMEOUT:-300s}"

echo ""
echo "╔══════════════════════════════════════════════════╗"
echo "║         DevOps Dashboard — Deploy Script         ║"
echo "╚══════════════════════════════════════════════════╝"
echo ""
log "Namespace  : ${NAMESPACE}"
log "Deployment : ${DEPLOYMENT}"
log "Image      : ${IMAGE}"
log "Timeout    : ${TIMEOUT}"
echo ""

# ── Pre-flight checks ─────────────────────────────────────────
log "Running pre-flight checks..."

command -v kubectl >/dev/null 2>&1 || error "kubectl not found. Install kubectl first."

kubectl cluster-info >/dev/null 2>&1 || error "Cannot connect to Kubernetes cluster. Is Minikube running?"

success "Pre-flight checks passed"

# ── Apply Manifests ───────────────────────────────────────────
log "Applying Kubernetes manifests..."

kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/configmap.yaml  -n "${NAMESPACE}"
kubectl apply -f k8s/deployment.yaml -n "${NAMESPACE}"
kubectl apply -f k8s/service.yaml    -n "${NAMESPACE}"
kubectl apply -f k8s/ingress.yaml    -n "${NAMESPACE}"

success "Manifests applied"

# ── Update Image ──────────────────────────────────────────────
log "Updating deployment image to: ${IMAGE}"

kubectl set image deployment/"${DEPLOYMENT}" \
  "${DEPLOYMENT}"="${IMAGE}" \
  -n "${NAMESPACE}"

success "Image updated"

# ── Wait for Rollout ──────────────────────────────────────────
log "Waiting for rollout to complete (timeout: ${TIMEOUT})..."

if kubectl rollout status deployment/"${DEPLOYMENT}" \
    -n "${NAMESPACE}" \
    --timeout="${TIMEOUT}"; then
  success "Rollout completed successfully"
else
  error "Rollout timed out or failed. Run: kubectl rollout undo deployment/${DEPLOYMENT} -n ${NAMESPACE}"
fi

# ── Show Status ───────────────────────────────────────────────
echo ""
log "Deployment Status:"
kubectl get deployment "${DEPLOYMENT}" -n "${NAMESPACE}" -o wide

echo ""
log "Pod Status:"
kubectl get pods -n "${NAMESPACE}" -l app="${DEPLOYMENT}" -o wide

echo ""
log "Service Status:"
kubectl get service "${DEPLOYMENT}" -n "${NAMESPACE}"

# ── Get Access URL ────────────────────────────────────────────
echo ""
MINIKUBE_IP=$(minikube ip 2>/dev/null || echo "localhost")
NODE_PORT=$(kubectl get service "${DEPLOYMENT}" -n "${NAMESPACE}" \
  -o jsonpath='{.spec.ports[0].nodePort}' 2>/dev/null || echo "30080")

success "Deployment complete!"
echo ""
echo -e "${GREEN}  Access URL: http://${MINIKUBE_IP}:${NODE_PORT}${NC}"
echo -e "${GREEN}  Health:     http://${MINIKUBE_IP}:${NODE_PORT}/health${NC}"
echo -e "${GREEN}  API Info:   http://${MINIKUBE_IP}:${NODE_PORT}/api/info${NC}"
echo ""
