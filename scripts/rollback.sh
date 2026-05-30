#!/bin/bash
# ═══════════════════════════════════════════════════════════════
# rollback.sh — Rollback DevOps Dashboard to previous version
# Usage: ./scripts/rollback.sh [--revision=N]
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
REVISION="${1:-}"   # Optional: --revision=N for specific version
TIMEOUT="120s"

echo ""
echo "╔══════════════════════════════════════════════════╗"
echo "║         DevOps Dashboard — Rollback Script       ║"
echo "╚══════════════════════════════════════════════════╝"
echo ""
warn "Initiating rollback for deployment: ${DEPLOYMENT}"
warn "Namespace: ${NAMESPACE}"
echo ""

# ── Pre-flight ────────────────────────────────────────────────
command -v kubectl >/dev/null 2>&1 || error "kubectl not found"
kubectl cluster-info >/dev/null 2>&1 || error "Cannot connect to Kubernetes cluster"

# ── Show Rollout History ──────────────────────────────────────
log "Rollout history:"
kubectl rollout history deployment/"${DEPLOYMENT}" -n "${NAMESPACE}" || true
echo ""

# ── Show Current Image ────────────────────────────────────────
CURRENT_IMAGE=$(kubectl get deployment "${DEPLOYMENT}" -n "${NAMESPACE}" \
  -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null || echo "unknown")
warn "Current image: ${CURRENT_IMAGE}"

# ── Perform Rollback ──────────────────────────────────────────
if [ -n "${REVISION}" ]; then
  log "Rolling back to revision: ${REVISION}"
  kubectl rollout undo deployment/"${DEPLOYMENT}" \
    -n "${NAMESPACE}" \
    --to-revision="${REVISION}"
else
  log "Rolling back to previous version..."
  kubectl rollout undo deployment/"${DEPLOYMENT}" -n "${NAMESPACE}"
fi

# ── Wait for Rollback ─────────────────────────────────────────
log "Waiting for rollback to complete..."

if kubectl rollout status deployment/"${DEPLOYMENT}" \
    -n "${NAMESPACE}" \
    --timeout="${TIMEOUT}"; then
  success "Rollback completed successfully"
else
  error "Rollback failed. Manual intervention required."
fi

# ── Verify Rollback ───────────────────────────────────────────
echo ""
log "Post-rollback status:"

NEW_IMAGE=$(kubectl get deployment "${DEPLOYMENT}" -n "${NAMESPACE}" \
  -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null || echo "unknown")

success "Rolled back to image: ${NEW_IMAGE}"

echo ""
kubectl get pods -n "${NAMESPACE}" -l app="${DEPLOYMENT}"

# ── Health Check ──────────────────────────────────────────────
echo ""
log "Running health check after rollback..."
sleep 10

MINIKUBE_IP=$(minikube ip 2>/dev/null || echo "localhost")
NODE_PORT=$(kubectl get service "${DEPLOYMENT}" -n "${NAMESPACE}" \
  -o jsonpath='{.spec.ports[0].nodePort}' 2>/dev/null || echo "30080")

HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" \
  "http://${MINIKUBE_IP}:${NODE_PORT}/health" 2>/dev/null || echo "000")

if [ "${HTTP_STATUS}" = "200" ]; then
  success "Health check passed after rollback (HTTP ${HTTP_STATUS})"
else
  warn "Health check returned HTTP ${HTTP_STATUS} — pods may still be starting"
fi

echo ""
success "Rollback process complete"
echo ""
