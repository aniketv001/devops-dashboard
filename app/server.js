/**
 * DevOps Dashboard - Main Server
 * Production-ready Express.js application
 */

require('dotenv').config();
const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
const path = require('path');
const apiRoutes = require('./routes/api');

const app = express();
const PORT = process.env.PORT || 3000;
const HOST = process.env.HOST || '0.0.0.0';

// ─── Security Middleware ───────────────────────────────────────────────────────
app.use(helmet({
  contentSecurityPolicy: {
    directives: {
      defaultSrc: ["'self'"],
      styleSrc: ["'self'", "'unsafe-inline'", "https://fonts.googleapis.com"],
      fontSrc: ["'self'", "https://fonts.gstatic.com"],
      scriptSrc: ["'self'", "'unsafe-inline'"],
      imgSrc: ["'self'", "data:", "https:"],
    },
  },
}));

// ─── CORS ─────────────────────────────────────────────────────────────────────
app.use(cors({
  origin: process.env.ALLOWED_ORIGINS || '*',
  methods: ['GET', 'POST', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization'],
}));

// ─── Request Logging ──────────────────────────────────────────────────────────
app.use(morgan(process.env.NODE_ENV === 'production' ? 'combined' : 'dev'));

// ─── Body Parsing ─────────────────────────────────────────────────────────────
app.use(express.json({ limit: '10kb' }));
app.use(express.urlencoded({ extended: true, limit: '10kb' }));

// ─── Static Files ─────────────────────────────────────────────────────────────
app.use(express.static(path.join(__dirname, 'public')));

// ─── API Routes ───────────────────────────────────────────────────────────────
app.use('/', apiRoutes);

// ─── 404 Handler ──────────────────────────────────────────────────────────────
app.use((req, res) => {
  res.status(404).json({
    status: 'error',
    message: `Route ${req.originalUrl} not found`,
    timestamp: new Date().toISOString(),
  });
});

// ─── Global Error Handler ─────────────────────────────────────────────────────
// eslint-disable-next-line no-unused-vars
app.use((err, _req, res, _next) => {
  console.error(`[ERROR] ${err.stack}`);
  res.status(err.status || 500).json({
    status: 'error',
    message: process.env.NODE_ENV === 'production'
      ? 'Internal Server Error'
      : err.message,
    timestamp: new Date().toISOString(),
  });
});

// ─── Start Server (only when run directly, not when required by tests) ────────
let server;
if (require.main === module) {
  server = app.listen(PORT, HOST, () => {
    console.log('╔══════════════════════════════════════════════════╗');
    console.log('║         DevOps Dashboard - Server Started        ║');
    console.log('╠══════════════════════════════════════════════════╣');
    console.log(`║  Environment : ${(process.env.NODE_ENV || 'development').padEnd(33)}║`);
    console.log(`║  Host        : ${HOST.padEnd(33)}║`);
    console.log(`║  Port        : ${String(PORT).padEnd(33)}║`);
    console.log(`║  Version     : ${(process.env.APP_VERSION || '1.0.0').padEnd(33)}║`);
    console.log(`║  Build       : ${(process.env.BUILD_NUMBER || 'local').padEnd(33)}║`);
    console.log('╚══════════════════════════════════════════════════╝');
  });
} else {
  // When required by tests, supertest manages its own server binding
  server = app;
}

// ─── Graceful Shutdown ────────────────────────────────────────────────────────
process.on('SIGTERM', () => {
  console.log('[INFO] SIGTERM received. Shutting down gracefully...');
  if (server && typeof server.close === 'function') {
    server.close(() => {
      console.log('[INFO] Server closed.');
      process.exit(0);
    });
  } else {
    process.exit(0);
  }
});

process.on('SIGINT', () => {
  console.log('[INFO] SIGINT received. Shutting down gracefully...');
  if (server && typeof server.close === 'function') {
    server.close(() => {
      console.log('[INFO] Server closed.');
      process.exit(0);
    });
  } else {
    process.exit(0);
  }
});

module.exports = app;
