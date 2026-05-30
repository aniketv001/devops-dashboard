#!/bin/bash
# ═══════════════════════════════════════════════════════════════
# verify.sh — Verify DevOps Dashboard deployment health
# Usage: ./scripts/verify.sh
# Exit 0 = all checks passed | Exit 1 = one or more checks failed
# ═══════════════════════════════════════════════════════════════

set -uo pipefail

# ── Colors ────────────────────────────────────────────────────
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
CYAN='\033[0;36m'; NC='\033[0m'

PASS=0; FAIL=0

pass() { echo -e "${GREEN}  ✅ PASS: $*${NC}"; ((PASS++)); }
fail() { echo -e "${RED}  ❌ FAIL: $*${NC}"; ((FAIL++)); }
info() { echo -e "${CYAN}  ℹ  $*${NC}"; }
warn() { echo -e "${YELLOW}  ⚠️  $*${NC}"; }

# ── Configuration ─────────────────────────────────────────────
NAMESPACE="${K8S_NAMESPACE:-devops}"
DEPLOYMENT="${K8S_DEPLOYMENT:-devops-dashboard}"
EXPECTED_REPLICAS="${EXPECTED_REPLICAS:-3}"
MINIKUBE_IP=$(minikube ip 2>/dev/null || echo "localhost")
NODE_PORT="${NODE_PORT:-30080}"
BASE_URL="http://${MINIKUBE_IP}:${NODE_PORT}"
CURL_TIMEOUT=10

echo ""
echo "╔══════════════════════════════════════════════════╗"
echo "║         DevOps Dashboard — Verify Script         ║"
echo "╚══════════════════════════════════════════════════╝"
echo ""
info "Namespace  : ${NAMESPACE}"
info "Deployment : ${DEPLOYMENT}"
info "Base URL   : ${BASE_URL}"
echo ""

# ── Check 1: kubectl available ────────────────────────────────
echo "── Check 1: kubectl availability ──────────────────"
if command -v kubectl >/dev/null 2>&1; then
  pass "kubectl is available"
else
  fail "kubectl not found"
fi

# ── Check 2: Cluster reachable ────────────────────────────────
echo "── Check 2: Kubernetes cluster ────────────────────"
if kubectl cluster-info >/dev/null 2>&1; then
  pass "Kubernetes cluster is reachable"
else
  fail "Cannot connect to Kubernetes cluster"
fi

# ── Check 3: Namespace exists ─────────────────────────────────
echo "── Check 3: Namespace ─────────────────────────────"
if kubectl get namespace "${NAMESPACE}" >/dev/null 2>&1; then
  pass "Namespace '${NAMESPACE}' exists"
else
  fail "Namespace '${NAMESPACE}' not found"
fi

# ── Check 4: Deployment exists ────────────────────────────────
echo "── Check 4: Deployment ────────────────────────────"
if kubectl get deployment "${DEPLOYMENT}" -n "${NAMESPACE}" >/dev/null 2>&1; then
  pass "Deployment '${DEPLOYMENT}' exists"
else
  fail "Deployment '${DEPLOYMENT}' not found in namespace '${NAMESPACE}'"
fi

# ── Check 5: Pods running ─────────────────────────────────────
echo "── Check 5: Pods running ──────────────────────────"
RUNNING_PODS=$(kubectl get pods -n "${NAMESPACE}" \
  -l app="${DEPLOYMENT}" \
  --field-selector=status.phase=Running \
  --no-headers 2>/dev/null | wc -l | tr -d ' ')

if [ "${RUNNING_PODS}" -ge 1 ]; then
  pass "${RUNNING_PODS} pod(s) running"
else
  fail "No running pods found for deployment '${DEPLOYMENT}'"
  kubectl get pods -n "${NAMESPACE}" -l app="${DEPLOYMENT}" 2>/dev/null || true
fi

# ── Check 6: Desired replicas available ───────────────────────
echo "── Check 6: Replica availability ──────────────────"
AVAILABLE=$(kubectl get deployment "${DEPLOYMENT}" -n "${NAMESPACE}" \
  -o jsonpath='{.status.availableReplicas}' 2>/dev/null || echo "0")
DESIRED=$(kubectl get deployment "${DEPLOYMENT}" -n "${NAMESPACE}" \
  -o jsonpath='{.spec.replicas}' 2>/dev/null || echo "${EXPECTED_REPLICAS}")

if [ "${AVAILABLE}" = "${DESIRED}" ]; then
  pass "All ${AVAILABLE}/${DESIRED} replicas available"
else
  warn "Only ${AVAILABLE}/${DESIRED} replicas available (may still be rolling out)"
fi

# ── Check 7: Service exists ───────────────────────────────────
echo "── Check 7: Service ───────────────────────────────"
if kubectl get service "${DEPLOYMENT}" -n "${NAMESPACE}" >/dev/null 2>&1; then
  pass "Service '${DEPLOYMENT}' exists"
else
  fail "Service '${DEPLOYMENT}' not found"
fi

# ── Check 8: Health endpoint ──────────────────────────────────
echo "── Check 8: Health endpoint ───────────────────────"
HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" \
  --connect-timeout "${CURL_TIMEOUT}" \
  --max-time "${CURL_TIMEOUT}" \
  "${BASE_URL}/health" 2>/dev/null || echo "000")

if [ "${HTTP_STATUS}" = "200" ]; then
  pass "Health endpoint returned HTTP ${HTTP_STATUS}"
else
  fail "Health endpoint returned HTTP ${HTTP_STATUS} (expected 200)"
fi

# ── Check 9: Health response body ────────────────────────────
echo "── Check 9: Health response body ──────────────────"
HEALTH_BODY=$(curl -s \
  --connect-timeout "${CURL_TIMEOUT}" \
  --max-time "${CURL_TIMEOUT}" \
  "${BASE_URL}/health" 2>/dev/null || echo "{}")

if echo "${HEALTH_BODY}" | grep -q '"status":"UP"'; then
  pass "Health response contains status:UP"
else
  fail "Health response does not contain status:UP — got: ${HEALTH_BODY}"
fi

# ── Check 10: API info endpoint ───────────────────────────────
echo "── Check 10: API info endpoint ─────────────────────"
API_STATUS=$(curl -s -o /dev/null -w "%{http_code}" \
  --connect-timeout "${CURL_TIMEOUT}" \
  --max-time "${CURL_TIMEOUT}" \
  "${BASE_URL}/api/info" 2>/dev/null || echo "000")

if [ "${API_STATUS}" = "200" ]; then
  pass "API info endpoint returned HTTP ${API_STATUS}"
else
  fail "API info endpoint returned HTTP ${API_STATUS}"
fi

# ── Check 11: API version endpoint ───────────────────────────
echo "── Check 11: API version endpoint ──────────────────"
VER_STATUS=$(curl -s -o /dev/null -w "%{http_code}" \
  --connect-timeout "${CURL_TIMEOUT}" \
  --max-time "${CURL_TIMEOUT}" \
  "${BASE_URL}/api/version" 2>/dev/null || echo "000")

if [ "${VER_STATUS}" = "200" ]; then
  pass "API version endpoint returned HTTP ${VER_STATUS}"
else
  fail "API version endpoint returned HTTP ${VER_STATUS}"
fi

# ── Summary ───────────────────────────────────────────────────
echo ""
echo "══════════════════════════════════════════════════"
echo "  Verification Summary"
echo "══════════════════════════════════════════════════"
echo -e "  ${GREEN}Passed: ${PASS}${NC}"
echo -e "  ${RED}Failed: ${FAIL}${NC}"
echo "══════════════════════════════════════════════════"
echo ""

if [ "${FAIL}" -eq 0 ]; then
  echo -e "${GREEN}  ✅ All checks passed — deployment is healthy${NC}"
  echo ""
  exit 0
else
  echo -e "${RED}  ❌ ${FAIL} check(s) failed — review the output above${NC}"
  echo ""
  exit 1
fi
