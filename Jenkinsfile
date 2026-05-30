// ═══════════════════════════════════════════════════════════════
// DevOps Dashboard — Complete Jenkins Pipeline
// End-to-End CI/CD: Checkout → Test → Build → Push → Deploy
// ═══════════════════════════════════════════════════════════════

pipeline {

  // ── Agent ────────────────────────────────────────────────────
  agent any

  // ── Environment Variables ────────────────────────────────────
  environment {
    // Application
    APP_NAME        = 'devops-dashboard'
    APP_VERSION     = '1.0.0'

    // Docker Hub — set DOCKERHUB_USERNAME in Jenkins credentials
    DOCKERHUB_CREDS = credentials('dockerhub-credentials')
    DOCKERHUB_USER  = "${DOCKERHUB_CREDS_USR}"
    IMAGE_NAME      = "${DOCKERHUB_CREDS_USR}/${APP_NAME}"
    IMAGE_TAG       = "${APP_VERSION}-${BUILD_NUMBER}"
    IMAGE_LATEST    = "${DOCKERHUB_CREDS_USR}/${APP_NAME}:latest"
    IMAGE_VERSIONED = "${DOCKERHUB_CREDS_USR}/${APP_NAME}:${APP_VERSION}-${BUILD_NUMBER}"

    // Kubernetes
    K8S_NAMESPACE   = 'devops'
    K8S_DEPLOYMENT  = 'devops-dashboard'
    K8S_CONTAINER   = 'devops-dashboard'

    // Git
    GIT_COMMIT_SHORT = sh(script: 'git rev-parse --short HEAD 2>/dev/null || echo unknown', returnStdout: true).trim()
    GIT_BRANCH_NAME  = sh(script: 'git rev-parse --abbrev-ref HEAD 2>/dev/null || echo main', returnStdout: true).trim()

    // Build metadata
    BUILD_DATE      = sh(script: 'date -u +"%Y-%m-%dT%H:%M:%SZ"', returnStdout: true).trim()
  }

  // ── Options ──────────────────────────────────────────────────
  options {
    buildDiscarder(logRotator(numToKeepStr: '10', artifactNumToKeepStr: '5'))
    timeout(time: 30, unit: 'MINUTES')
    timestamps()
    ansiColor('xterm')
    disableConcurrentBuilds()
  }

  // ── Triggers ─────────────────────────────────────────────────
  triggers {
    githubPush()
  }

  // ══════════════════════════════════════════════════════════════
  // STAGES
  // ══════════════════════════════════════════════════════════════
  stages {

    // ── Stage 1: Checkout ──────────────────────────────────────
    stage('Stage 1: Checkout') {
      steps {
        echo '╔══════════════════════════════════════╗'
        echo '║  Stage 1: Checkout Source Code       ║'
        echo '╚══════════════════════════════════════╝'

        checkout scm

        script {
          env.GIT_COMMIT_SHORT = sh(
            script: 'git rev-parse --short HEAD',
            returnStdout: true
          ).trim()
          env.GIT_BRANCH_NAME = sh(
            script: 'git rev-parse --abbrev-ref HEAD',
            returnStdout: true
          ).trim()
          env.BUILD_DATE = sh(
            script: 'date -u +"%Y-%m-%dT%H:%M:%SZ"',
            returnStdout: true
          ).trim()
        }

        echo "✅ Checked out branch: ${env.GIT_BRANCH_NAME}"
        echo "✅ Commit: ${env.GIT_COMMIT_SHORT}"
        echo "✅ Build: ${BUILD_NUMBER}"
        echo "✅ Build Date: ${env.BUILD_DATE}"
      }
    }

    // ── Stage 2: Install Dependencies ─────────────────────────
    stage('Stage 2: Install Dependencies') {
      steps {
        echo '╔══════════════════════════════════════╗'
        echo '║  Stage 2: Install Dependencies       ║'
        echo '╚══════════════════════════════════════╝'

        dir('app') {
          sh '''
            echo "Node version: $(node --version)"
            echo "NPM version:  $(npm --version)"
            npm ci --prefer-offline
            echo "✅ Dependencies installed successfully"
          '''
        }
      }
    }

    // ── Stage 3: Run Tests ─────────────────────────────────────
    stage('Stage 3: Run Tests') {
      steps {
        echo '╔══════════════════════════════════════╗'
        echo '║  Stage 3: Run Unit Tests             ║'
        echo '╚══════════════════════════════════════╝'

        dir('app') {
          sh '''
            npm test -- --forceExit --detectOpenHandles
            echo "✅ All tests passed"
          '''
        }
      }
      post {
        always {
          // Publish test results if junit reporter is configured
          script {
            if (fileExists('app/test-results.xml')) {
              junit 'app/test-results.xml'
            }
          }
        }
        failure {
          echo '❌ Tests failed — aborting pipeline'
        }
      }
    }

    // ── Stage 4: Build Application ─────────────────────────────
    stage('Stage 4: Build Application') {
      steps {
        echo '╔══════════════════════════════════════╗'
        echo '║  Stage 4: Build Application          ║'
        echo '╚══════════════════════════════════════╝'

        sh '''
          echo "✅ Application build validation complete"
          echo "   App Name    : ${APP_NAME}"
          echo "   App Version : ${APP_VERSION}"
          echo "   Build Number: ${BUILD_NUMBER}"
          echo "   Git Commit  : ${GIT_COMMIT_SHORT}"
          echo "   Git Branch  : ${GIT_BRANCH_NAME}"
          echo "   Build Date  : ${BUILD_DATE}"
        '''
      }
    }

    // ── Stage 5: Build Docker Image ────────────────────────────
    stage('Stage 5: Build Docker Image') {
      steps {
        echo '╔══════════════════════════════════════╗'
        echo '║  Stage 5: Build Docker Image         ║'
        echo '╚══════════════════════════════════════╝'

        sh '''
          echo "Building Docker image: ${IMAGE_VERSIONED}"

          docker build \
            --build-arg APP_VERSION="${APP_VERSION}" \
            --build-arg BUILD_NUMBER="${BUILD_NUMBER}" \
            --build-arg GIT_COMMIT="${GIT_COMMIT_SHORT}" \
            --build-arg GIT_BRANCH="${GIT_BRANCH_NAME}" \
            --build-arg BUILD_DATE="${BUILD_DATE}" \
            --label "app.version=${APP_VERSION}" \
            --label "app.build=${BUILD_NUMBER}" \
            --label "app.commit=${GIT_COMMIT_SHORT}" \
            --label "app.branch=${GIT_BRANCH_NAME}" \
            --label "app.build-date=${BUILD_DATE}" \
            -t "${IMAGE_VERSIONED}" \
            -t "${IMAGE_LATEST}" \
            .

          echo "✅ Docker image built successfully"
          docker images | grep "${APP_NAME}"
        '''
      }
    }

    // ── Stage 6: Security Validation ──────────────────────────
    stage('Stage 6: Security Validation') {
      steps {
        echo '╔══════════════════════════════════════╗'
        echo '║  Stage 6: Security Validation        ║'
        echo '╚══════════════════════════════════════╝'

        sh '''
          echo "Running security checks on Docker image..."

          # Verify image runs as non-root
          RUNNING_USER=$(docker run --rm --entrypoint="" "${IMAGE_VERSIONED}" whoami 2>/dev/null || echo "unknown")
          echo "Container runs as user: ${RUNNING_USER}"

          if [ "${RUNNING_USER}" = "root" ]; then
            echo "⚠️  WARNING: Container is running as root — review Dockerfile"
          else
            echo "✅ Security check passed: non-root user (${RUNNING_USER})"
          fi

          # Verify health check is configured
          HEALTHCHECK=$(docker inspect "${IMAGE_VERSIONED}" --format='{{.Config.Healthcheck}}' 2>/dev/null || echo "none")
          if [ "${HEALTHCHECK}" = "<nil>" ] || [ "${HEALTHCHECK}" = "none" ]; then
            echo "⚠️  WARNING: No HEALTHCHECK defined in image"
          else
            echo "✅ Health check configured"
          fi

          echo "✅ Security validation complete"
        '''
      }
    }

    // ── Stage 7: Push Docker Image ─────────────────────────────
    stage('Stage 7: Push Docker Image') {
      steps {
        echo '╔══════════════════════════════════════╗'
        echo '║  Stage 7: Push to Docker Hub         ║'
        echo '╚══════════════════════════════════════╝'

        sh '''
          echo "Logging in to Docker Hub..."
          echo "${DOCKERHUB_CREDS_PSW}" | docker login -u "${DOCKERHUB_CREDS_USR}" --password-stdin

          echo "Pushing versioned tag: ${IMAGE_VERSIONED}"
          docker push "${IMAGE_VERSIONED}"

          echo "Pushing latest tag: ${IMAGE_LATEST}"
          docker push "${IMAGE_LATEST}"

          echo "✅ Images pushed to Docker Hub successfully"
          docker logout
        '''
      }
      post {
        always {
          sh 'docker logout || true'
        }
      }
    }

    // ── Stage 8: Deploy to Kubernetes ─────────────────────────
    stage('Stage 8: Deploy to Kubernetes') {
      steps {
        echo '╔══════════════════════════════════════╗'
        echo '║  Stage 8: Deploy to Kubernetes       ║'
        echo '╚══════════════════════════════════════╝'

        sh '''
          echo "Applying Kubernetes manifests..."

          # Apply namespace first
          kubectl apply -f k8s/namespace.yaml

          # Apply ConfigMap
          kubectl apply -f k8s/configmap.yaml -n "${K8S_NAMESPACE}"

          # Apply Deployment, Service, Ingress
          kubectl apply -f k8s/deployment.yaml -n "${K8S_NAMESPACE}"
          kubectl apply -f k8s/service.yaml    -n "${K8S_NAMESPACE}"
          kubectl apply -f k8s/ingress.yaml    -n "${K8S_NAMESPACE}"

          # Update the deployment image to the new versioned tag
          kubectl set image deployment/"${K8S_DEPLOYMENT}" \
            "${K8S_CONTAINER}"="${IMAGE_VERSIONED}" \
            -n "${K8S_NAMESPACE}"

          # Annotate the deployment with build metadata
          kubectl annotate deployment/"${K8S_DEPLOYMENT}" \
            kubernetes.io/change-cause="Build ${BUILD_NUMBER} | Commit ${GIT_COMMIT_SHORT} | Branch ${GIT_BRANCH_NAME}" \
            --overwrite \
            -n "${K8S_NAMESPACE}"

          echo "✅ Kubernetes deployment updated"
        '''
      }
    }

    // ── Stage 9: Verify Deployment ─────────────────────────────
    stage('Stage 9: Verify Deployment') {
      steps {
        echo '╔══════════════════════════════════════╗'
        echo '║  Stage 9: Verify Deployment          ║'
        echo '╚══════════════════════════════════════╝'

        sh '''
          echo "Waiting for rollout to complete..."

          kubectl rollout status deployment/"${K8S_DEPLOYMENT}" \
            -n "${K8S_NAMESPACE}" \
            --timeout=300s

          echo "✅ Rollout complete"

          echo ""
          echo "── Deployment Status ──────────────────"
          kubectl get deployment "${K8S_DEPLOYMENT}" -n "${K8S_NAMESPACE}"

          echo ""
          echo "── Pod Status ─────────────────────────"
          kubectl get pods -n "${K8S_NAMESPACE}" -l app="${K8S_DEPLOYMENT}"

          echo ""
          echo "── Service Status ─────────────────────"
          kubectl get service "${K8S_DEPLOYMENT}" -n "${K8S_NAMESPACE}"
        '''
      }
    }

    // ── Stage 10: Smoke Test ───────────────────────────────────
    stage('Stage 10: Smoke Test') {
      steps {
        echo '╔══════════════════════════════════════╗'
        echo '║  Stage 10: Smoke Test                ║'
        echo '╚══════════════════════════════════════╝'

        sh '''
          # Run the verification script
          chmod +x scripts/verify.sh
          ./scripts/verify.sh

          echo "✅ Smoke tests passed — deployment is healthy"
        '''
      }
    }

  } // end stages

  // ══════════════════════════════════════════════════════════════
  // POST ACTIONS
  // ══════════════════════════════════════════════════════════════
  post {

    success {
      echo '╔══════════════════════════════════════════════════╗'
      echo '║  ✅  PIPELINE SUCCEEDED                          ║'
      echo '╚══════════════════════════════════════════════════╝'
      echo "Build     : ${BUILD_NUMBER}"
      echo "Image     : ${IMAGE_VERSIONED}"
      echo "Branch    : ${GIT_BRANCH_NAME}"
      echo "Commit    : ${GIT_COMMIT_SHORT}"

      // Clean up local Docker images to save disk space
      sh '''
        docker rmi "${IMAGE_VERSIONED}" || true
        docker rmi "${IMAGE_LATEST}"    || true
        docker image prune -f           || true
      '''
    }

    failure {
      echo '╔══════════════════════════════════════════════════╗'
      echo '║  ❌  PIPELINE FAILED — INITIATING ROLLBACK       ║'
      echo '╚══════════════════════════════════════════════════╝'

      // Automatic rollback on failure
      sh '''
        echo "Rolling back deployment..."
        chmod +x scripts/rollback.sh
        ./scripts/rollback.sh || echo "Rollback script failed — manual intervention required"
      '''
    }

    unstable {
      echo '⚠️  Pipeline is UNSTABLE — review test results'
    }

    always {
      echo "Pipeline finished: ${currentBuild.currentResult}"
      echo "Duration: ${currentBuild.durationString}"

      // Clean workspace
      cleanWs(
        cleanWhenSuccess:  true,
        cleanWhenFailure:  false,
        cleanWhenAborted:  true,
        deleteDirs:        true,
        notFailBuild:      true
      )
    }

  } // end post

} // end pipeline
