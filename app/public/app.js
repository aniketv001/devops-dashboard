/**
 * DevOps Dashboard — Frontend JavaScript
 * Fetches live data from the API and updates the UI
 */

'use strict';

// ── Live Clock ────────────────────────────────────────────────
function updateClock() {
  const el = document.getElementById('liveClock');
  if (el) {
    const now = new Date();
    el.textContent = now.toLocaleString('en-US', {
      month: 'short', day: '2-digit', year: 'numeric',
      hour: '2-digit', minute: '2-digit', second: '2-digit',
      hour12: false,
    });
  }
}
setInterval(updateClock, 1000);
updateClock();

// ── Helpers ───────────────────────────────────────────────────
function setText(id, value, fallback = '—') {
  const el = document.getElementById(id);
  if (el) el.textContent = value || fallback;
}

function formatUptime(seconds) {
  const d = Math.floor(seconds / 86400);
  const h = Math.floor((seconds % 86400) / 3600);
  const m = Math.floor((seconds % 3600) / 60);
  const s = seconds % 60;
  if (d > 0) return `${d}d ${h}h ${m}m`;
  if (h > 0) return `${h}h ${m}m ${s}s`;
  if (m > 0) return `${m}m ${s}s`;
  return `${s}s`;
}

function formatDate(iso) {
  if (!iso || iso === 'unknown') return iso;
  try {
    return new Date(iso).toLocaleString('en-US', {
      month: 'short', day: '2-digit', year: 'numeric',
      hour: '2-digit', minute: '2-digit', hour12: false,
    });
  } catch { return iso; }
}

function setApiStatus(id, ok) {
  const el = document.getElementById(id);
  if (!el) return;
  el.textContent = ok ? '200 OK' : 'ERROR';
  el.style.background = ok ? 'rgba(63,185,80,.15)' : 'rgba(248,81,73,.15)';
  el.style.color       = ok ? '#3fb950' : '#f85149';
  el.style.border      = ok ? '1px solid #3fb950' : '1px solid #f85149';
}

function setHealthStatus(ok) {
  const badge = document.getElementById('statusBadge');
  const text  = document.getElementById('statusText');
  const dot   = badge?.querySelector('.status-dot');
  if (text) text.textContent = ok ? 'Healthy' : 'Degraded';
  if (dot)  dot.style.background = ok ? '#3fb950' : '#f85149';
}

// ── Fetch /api/info and populate cards ────────────────────────
async function loadDashboard() {
  try {
    const res  = await fetch('/api/info');
    const data = await res.json();

    const b = data.build   || {};
    const s = data.system  || {};
    const d = data.deployment || {};

    // Build card
    setText('appName',     b.appName);
    setText('version',     b.version);
    setText('buildNumber', b.buildNumber);
    setText('gitBranch',   b.gitBranch);
    setText('gitCommit',   (b.gitCommit || '').substring(0, 10));
    setText('buildDate',   formatDate(b.buildDate));
    setText('deployedBy',  b.deployedBy);

    // Deployment card
    setText('deployStatus',     d.status);
    setText('environment',      b.environment);
    setText('replicas',         d.replicas);
    setText('dockerImage',      d.image);
    setText('lastDeploy',       formatDate(d.lastDeployment));
    setText('deploymentStatus', d.deploymentStatus);

    // Kubernetes card
    setText('namespace',      b.namespace);
    setText('deploymentName', b.deploymentName);
    setText('hostname',       s.hostname);
    setText('platform',       s.platform);
    setText('arch',           s.arch);
    setText('nodeVersion',    s.nodeVersion);

    // Container card
    setText('containerHostname', s.hostname);
    setText('uptime',            formatUptime(s.uptime || 0));
    setText('cpuCount',          s.cpuCount);
    setText('heapUsed',          s.memoryUsage?.heapUsed);
    setText('heapTotal',         s.memoryUsage?.heapTotal);
    setText('rss',               s.memoryUsage?.rss);

    setApiStatus('api-info', true);
  } catch (err) {
    console.error('[Dashboard] Failed to load /api/info:', err);
    setApiStatus('api-info', false);
  }
}

// ── Health check ──────────────────────────────────────────────
async function checkHealth() {
  try {
    const res  = await fetch('/health');
    const data = await res.json();
    const ok   = data.status === 'UP';
    setHealthStatus(ok);
    setApiStatus('api-health', ok);
  } catch {
    setHealthStatus(false);
    setApiStatus('api-health', false);
  }
}

// ── Test individual endpoints ─────────────────────────────────
async function testEndpoint(path) {
  const overlay = document.getElementById('modalOverlay');
  const title   = document.getElementById('modalTitle');
  const body    = document.getElementById('modalBody');

  title.textContent = `GET ${path}`;
  body.textContent  = 'Loading…';
  overlay.classList.add('open');

  try {
    const start = Date.now();
    const res   = await fetch(path, { headers: { Accept: 'application/json' } });
    const ms    = Date.now() - start;
    const data  = await res.json();

    body.textContent = JSON.stringify(data, null, 2);
    title.textContent = `GET ${path}  ·  ${res.status} ${res.statusText}  ·  ${ms}ms`;

    // Update status indicator
    const idMap = {
      '/':            'api-root',
      '/health':      'api-health',
      '/api/info':    'api-info',
      '/api/version': 'api-version',
      '/api/metrics': 'api-metrics',
    };
    if (idMap[path]) setApiStatus(idMap[path], res.ok);
  } catch (err) {
    body.textContent = `Error: ${err.message}`;
  }
}

function closeModal() {
  document.getElementById('modalOverlay').classList.remove('open');
}

// Close modal on Escape key
document.addEventListener('keydown', (e) => {
  if (e.key === 'Escape') closeModal();
});

// ── Probe remaining endpoints silently ───────────────────────
async function probeEndpoints() {
  const endpoints = [
    { path: '/',            id: 'api-root' },
    { path: '/api/version', id: 'api-version' },
    { path: '/api/metrics', id: 'api-metrics' },
  ];
  for (const ep of endpoints) {
    try {
      const res = await fetch(ep.path, { headers: { Accept: 'application/json' } });
      setApiStatus(ep.id, res.ok);
    } catch {
      setApiStatus(ep.id, false);
    }
  }
}

// ── Init ──────────────────────────────────────────────────────
async function init() {
  await Promise.all([loadDashboard(), checkHealth()]);
  await probeEndpoints();
}

init();

// Auto-refresh every 30 seconds
setInterval(init, 30_000);
