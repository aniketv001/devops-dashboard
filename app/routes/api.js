/**
 * DevOps Dashboard - API Routes
 * All application endpoints
 */

const express = require('express');
const os = require('os');
const router = express.Router();

// ─── Helper: Build Info Object ────────────────────────────────────────────────
const getBuildInfo = () => ({
  appName:       process.env.APP_NAME        || 'DevOps Dashboard',
  version:       process.env.APP_VERSION     || '1.0.0',
  buildNumber:   process.env.BUILD_NUMBER    || 'local',
  buildDate:     process.env.BUILD_DATE      || new Date().toISOString(),
  gitCommit:     process.env.GIT_COMMIT      || 'unknown',
  gitBranch:     process.env.GIT_BRANCH      || 'main',
  environment:   process.env.NODE_ENV        || 'development',
  deployedBy:    process.env.DEPLOYED_BY     || 'local',
  namespace:     process.env.K8S_NAMESPACE   || 'default',
  deploymentName:process.env.DEPLOYMENT_NAME || 'devops-dashboard',
});

// ─── Helper: System Info Object ───────────────────────────────────────────────
const getSystemInfo = () => ({
  hostname:      os.hostname(),
  platform:      os.platform(),
  arch:          os.arch(),
  nodeVersion:   process.version,
  uptime:        Math.floor(process.uptime()),
  memoryUsage:   {
    rss:         `${Math.round(process.memoryUsage().rss / 1024 / 1024)} MB`,
    heapUsed:    `${Math.round(process.memoryUsage().heapUsed / 1024 / 1024)} MB`,
    heapTotal:   `${Math.round(process.memoryUsage().heapTotal / 1024 / 1024)} MB`,
  },
  cpuCount:      os.cpus().length,
  loadAverage:   os.loadavg(),
});

// ─── GET / — Serve Dashboard (static handled by express.static) ───────────────
// This route is a fallback for the SPA; static middleware handles index.html first.
// We also expose a JSON response when Accept: application/json is sent.
router.get('/', (req, res, next) => {
  if (req.accepts('html')) {
    return next(); // let static middleware serve index.html
  }
  res.json({
    status: 'UP',
    message: 'DevOps Dashboard is running',
    timestamp: new Date().toISOString(),
    ...getBuildInfo(),
  });
});

// ─── GET /health ──────────────────────────────────────────────────────────────
router.get('/health', (req, res) => {
  res.status(200).json({
    status: 'UP',
    timestamp: new Date().toISOString(),
    uptime: Math.floor(process.uptime()),
    environment: process.env.NODE_ENV || 'development',
  });
});

// ─── GET /api/info ────────────────────────────────────────────────────────────
router.get('/api/info', (req, res) => {
  res.status(200).json({
    status: 'UP',
    timestamp: new Date().toISOString(),
    build: getBuildInfo(),
    system: getSystemInfo(),
    deployment: {
      status:          'Running',
      replicas:        process.env.REPLICAS        || '1',
      image:           process.env.DOCKER_IMAGE    || 'devops-dashboard:latest',
      lastDeployment:  process.env.LAST_DEPLOYMENT || new Date().toISOString(),
      deploymentStatus:'Available',
    },
  });
});

// ─── GET /api/version ─────────────────────────────────────────────────────────
router.get('/api/version', (req, res) => {
  res.status(200).json({
    version:     process.env.APP_VERSION  || '1.0.0',
    buildNumber: process.env.BUILD_NUMBER || 'local',
    gitCommit:   process.env.GIT_COMMIT   || 'unknown',
    gitBranch:   process.env.GIT_BRANCH   || 'main',
    releaseDate: process.env.BUILD_DATE   || new Date().toISOString(),
  });
});

// ─── GET /api/metrics (bonus lightweight metrics) ─────────────────────────────
router.get('/api/metrics', (req, res) => {
  const mem = process.memoryUsage();
  res.status(200).json({
    timestamp:   new Date().toISOString(),
    uptime:      Math.floor(process.uptime()),
    memory: {
      rss:       mem.rss,
      heapUsed:  mem.heapUsed,
      heapTotal: mem.heapTotal,
      external:  mem.external,
    },
    cpu: {
      count:     os.cpus().length,
      model:     os.cpus()[0]?.model || 'unknown',
      loadAvg:   os.loadavg(),
    },
    process: {
      pid:       process.pid,
      version:   process.version,
      platform:  process.platform,
    },
  });
});

module.exports = router;
