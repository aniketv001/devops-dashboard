# ═══════════════════════════════════════════════════════════════
# DevOps Dashboard — Multi-Stage Production Dockerfile
# Stage 1: Build/test  |  Stage 2: Production runtime
# ═══════════════════════════════════════════════════════════════

# ── Build Arguments (injected by Jenkins pipeline) ────────────
ARG APP_VERSION=1.0.0
ARG BUILD_NUMBER=local
ARG GIT_COMMIT=unknown
ARG GIT_BRANCH=main
ARG BUILD_DATE=unknown

# ── Stage 1: Builder ──────────────────────────────────────────
FROM node:18-alpine AS builder

LABEL maintainer="DevOps Engineer"
LABEL description="DevOps Dashboard CI/CD Application - Builder Stage"

# Re-declare ARGs so they are available in this stage
ARG APP_VERSION=1.0.0
ARG BUILD_NUMBER=local
ARG GIT_COMMIT=unknown
ARG GIT_BRANCH=main
ARG BUILD_DATE=unknown

# Set working directory
WORKDIR /build

# Copy dependency manifests first (layer cache optimization)
COPY app/package*.json ./

# Install ALL dependencies (including devDependencies for tests)
RUN npm ci --include=dev

# Copy application source
COPY app/ .

# Run tests during build to catch failures early
RUN npm test

# Prune dev dependencies — keep only production deps
RUN npm prune --production

# ── Stage 2: Production Runtime ───────────────────────────────
FROM node:18-alpine AS production

LABEL maintainer="DevOps Engineer"
LABEL description="DevOps Dashboard CI/CD Application"
LABEL version="1.0.0"

# Re-declare ARGs so they are available in this stage
ARG APP_VERSION=1.0.0
ARG BUILD_NUMBER=local
ARG GIT_COMMIT=unknown
ARG GIT_BRANCH=main
ARG BUILD_DATE=unknown

# Install dumb-init for proper PID 1 signal handling
RUN apk add --no-cache dumb-init curl

# Create non-root user and group for security
RUN addgroup -g 1001 -S appgroup && \
    adduser  -u 1001 -S appuser -G appgroup

# Set working directory
WORKDIR /app

# Copy production node_modules from builder
COPY --from=builder --chown=appuser:appgroup /build/node_modules ./node_modules

# Copy application source from builder
COPY --from=builder --chown=appuser:appgroup /build/ .

# Bake build metadata into the image as environment variables
# These are read by the app at runtime to display in the dashboard
ENV NODE_ENV=production \
    PORT=3000 \
    HOST=0.0.0.0 \
    APP_NAME="DevOps Dashboard" \
    APP_VERSION=${APP_VERSION} \
    BUILD_NUMBER=${BUILD_NUMBER} \
    GIT_COMMIT=${GIT_COMMIT} \
    GIT_BRANCH=${GIT_BRANCH} \
    BUILD_DATE=${BUILD_DATE}

# Expose application port
EXPOSE 3000

# Switch to non-root user
USER appuser

# Health check — Docker will mark container unhealthy if this fails
HEALTHCHECK --interval=30s --timeout=10s --start-period=15s --retries=3 \
  CMD curl -f http://localhost:3000/health || exit 1

# Use dumb-init as PID 1 to handle signals correctly
ENTRYPOINT ["dumb-init", "--"]

# Start the application
CMD ["node", "server.js"]
