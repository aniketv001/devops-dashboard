/**
 * DevOps Dashboard — Test Suite
 * Tests all API endpoints for correctness
 */

const request = require('supertest');
const app     = require('../server');

// ── /health ───────────────────────────────────────────────────
describe('GET /health', () => {
  it('should return 200 with status UP', async () => {
    const res = await request(app).get('/health');
    expect(res.statusCode).toBe(200);
    expect(res.body.status).toBe('UP');
  });

  it('should include timestamp', async () => {
    const res = await request(app).get('/health');
    expect(res.body.timestamp).toBeDefined();
    expect(new Date(res.body.timestamp).toString()).not.toBe('Invalid Date');
  });

  it('should include uptime as a number', async () => {
    const res = await request(app).get('/health');
    expect(typeof res.body.uptime).toBe('number');
    expect(res.body.uptime).toBeGreaterThanOrEqual(0);
  });
});

// ── /api/version ──────────────────────────────────────────────
describe('GET /api/version', () => {
  it('should return 200', async () => {
    const res = await request(app).get('/api/version');
    expect(res.statusCode).toBe(200);
  });

  it('should return version field', async () => {
    const res = await request(app).get('/api/version');
    expect(res.body.version).toBeDefined();
    expect(typeof res.body.version).toBe('string');
  });

  it('should return buildNumber field', async () => {
    const res = await request(app).get('/api/version');
    expect(res.body.buildNumber).toBeDefined();
  });

  it('should return gitBranch field', async () => {
    const res = await request(app).get('/api/version');
    expect(res.body.gitBranch).toBeDefined();
  });
});

// ── /api/info ─────────────────────────────────────────────────
describe('GET /api/info', () => {
  it('should return 200', async () => {
    const res = await request(app).get('/api/info');
    expect(res.statusCode).toBe(200);
  });

  it('should return status UP', async () => {
    const res = await request(app).get('/api/info');
    expect(res.body.status).toBe('UP');
  });

  it('should include build object', async () => {
    const res = await request(app).get('/api/info');
    expect(res.body.build).toBeDefined();
    expect(res.body.build.appName).toBeDefined();
    expect(res.body.build.version).toBeDefined();
  });

  it('should include system object', async () => {
    const res = await request(app).get('/api/info');
    expect(res.body.system).toBeDefined();
    expect(res.body.system.hostname).toBeDefined();
    expect(res.body.system.nodeVersion).toBeDefined();
  });

  it('should include deployment object', async () => {
    const res = await request(app).get('/api/info');
    expect(res.body.deployment).toBeDefined();
    expect(res.body.deployment.status).toBeDefined();
  });
});

// ── /api/metrics ──────────────────────────────────────────────
describe('GET /api/metrics', () => {
  it('should return 200', async () => {
    const res = await request(app).get('/api/metrics');
    expect(res.statusCode).toBe(200);
  });

  it('should include memory info', async () => {
    const res = await request(app).get('/api/metrics');
    expect(res.body.memory).toBeDefined();
    expect(res.body.memory.heapUsed).toBeDefined();
  });

  it('should include uptime', async () => {
    const res = await request(app).get('/api/metrics');
    expect(typeof res.body.uptime).toBe('number');
  });
});

// ── 404 handler ───────────────────────────────────────────────
describe('404 handler', () => {
  it('should return 404 for unknown routes', async () => {
    const res = await request(app).get('/this-route-does-not-exist');
    expect(res.statusCode).toBe(404);
    expect(res.body.status).toBe('error');
  });
});
