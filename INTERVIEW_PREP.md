# Interview Preparation — DevOps Dashboard Project

---

## Project Explanation (Tell me about this project)

> "I built an end-to-end CI/CD pipeline for a Node.js dashboard application. The pipeline is fully automated: when a developer pushes code to GitHub, a webhook triggers Jenkins, which runs 10 pipeline stages — checkout, dependency install, unit tests, Docker image build, security validation, Docker Hub push, Kubernetes deployment, rollout verification, and smoke tests. The app runs as 3 replicas in Kubernetes with rolling updates, readiness/liveness probes, and automatic rollback on failure. The entire stack uses Docker, Jenkins, Kubernetes (Minikube), GitHub, and Docker Hub."

---

## Jenkins Interview Questions (20)

**Q1. What is Jenkins and what problem does it solve?**
Jenkins is an open-source automation server that implements CI/CD pipelines. It solves the problem of manual, error-prone software delivery by automating build, test, and deployment workflows triggered by code changes.

**Q2. What is the difference between Declarative and Scripted Pipeline?**
Declarative Pipeline uses a structured `pipeline {}` block with predefined sections (stages, steps, post). It's easier to read and has built-in validation. Scripted Pipeline uses Groovy code inside `node {}` blocks — more flexible but harder to maintain. Declarative is the modern standard.

**Q3. What are Jenkins agents/nodes?**
Agents are machines that execute pipeline jobs. The controller (master) orchestrates jobs; agents (workers) run the actual build steps. You can have multiple agents for parallel execution or different environments (Linux, Windows, Docker).

**Q4. How do you store secrets in Jenkins?**
Using Jenkins Credentials Store (Manage Jenkins → Credentials). Secrets are stored encrypted and injected into pipelines via `credentials()` binding or `withCredentials {}` block. Never hardcode secrets in Jenkinsfile.

**Q5. What is a Webhook in Jenkins?**
A webhook is an HTTP callback from GitHub to Jenkins that triggers a pipeline when code is pushed. GitHub sends a POST request to `http://JENKINS_URL/github-webhook/` on push events.

**Q6. What does `cleanWs()` do in a pipeline?**
It deletes the workspace directory after the build, freeing disk space. Configured in the `post {}` block. You can conditionally clean only on success or always.

**Q7. What is the purpose of `post {}` in a Jenkinsfile?**
The `post {}` block defines actions that run after all stages complete, regardless of outcome. Sections include `always`, `success`, `failure`, `unstable`, and `aborted`.

**Q8. How do you implement parallel stages in Jenkins?**
Using the `parallel {}` directive inside a stage:
```groovy
stage('Parallel Tests') {
  parallel {
    stage('Unit Tests')        { steps { sh 'npm test' } }
    stage('Integration Tests') { steps { sh 'npm run test:integration' } }
  }
}
```

**Q9. What is `BUILD_NUMBER` in Jenkins?**
An auto-incrementing environment variable Jenkins provides for each build. Used to create unique Docker image tags like `myapp:1.0.0-42`.

**Q10. How do you trigger a Jenkins job from another job?**
Using the `build` step: `build job: 'other-job', parameters: [string(name: 'VERSION', value: '1.0.0')]`

**Q11. What is a Multibranch Pipeline?**
A Jenkins job type that automatically creates pipeline jobs for each branch in a repository. Uses Jenkinsfile from each branch. Ideal for feature branch workflows.

**Q12. How do you handle pipeline failures and rollbacks?**
In the `post { failure {} }` block, run a rollback script. In this project: `kubectl rollout undo deployment/devops-dashboard -n devops`.

**Q13. What is the difference between `sh` and `bat` in Jenkins?**
`sh` runs shell commands on Linux/Mac agents. `bat` runs batch commands on Windows agents. Use `isUnix()` to conditionally choose.

**Q14. How do you pass parameters to a Jenkins pipeline?**
Using `parameters {}` block:
```groovy
parameters {
  string(name: 'IMAGE_TAG', defaultValue: 'latest', description: 'Docker image tag')
  booleanParam(name: 'SKIP_TESTS', defaultValue: false)
}
```

**Q15. What is `stash` and `unstash` in Jenkins?**
`stash` saves files from one stage to be used in another stage (possibly on a different agent). `unstash` retrieves them. Useful for passing build artifacts between stages.

**Q16. How do you configure Jenkins to use Docker as an agent?**
Using the Docker Pipeline plugin with `agent { docker { image 'node:18-alpine' } }`. Jenkins pulls the image and runs the stage inside that container.

**Q17. What is Blue Ocean in Jenkins?**
Blue Ocean is a modern UI for Jenkins that provides a visual pipeline editor and better visualization of pipeline stages, parallel steps, and test results.

**Q18. How do you implement approval gates in Jenkins?**
Using `input` step:
```groovy
stage('Deploy to Production') {
  steps {
    input message: 'Deploy to production?', ok: 'Deploy'
    sh './scripts/deploy.sh'
  }
}
```

**Q19. What is the Jenkins shared library?**
A way to share common pipeline code across multiple Jenkinsfiles. Stored in a separate Git repository and loaded with `@Library('my-shared-lib')`. Reduces code duplication.

**Q20. How do you monitor Jenkins pipeline performance?**
Using the Pipeline Stage View plugin (visual stage durations), Build History, and integrating with external monitoring tools like Prometheus via the Prometheus Metrics plugin.

---

## Docker Interview Questions (20)

**Q1. What is Docker and how does it differ from a VM?**
Docker is a containerization platform. Containers share the host OS kernel and are isolated using Linux namespaces and cgroups. VMs include a full OS per instance. Containers start in milliseconds, use less memory, and are more portable.

**Q2. What is a Docker image vs a Docker container?**
An image is a read-only template (like a class). A container is a running instance of an image (like an object). Multiple containers can run from the same image.

**Q3. What is a multi-stage Docker build?**
A Dockerfile with multiple `FROM` statements. Each stage can copy artifacts from previous stages. The final image only contains what's needed for production, keeping it small and secure. Example: build/test in stage 1, copy only the app to a minimal stage 2.

**Q4. What is the difference between `CMD` and `ENTRYPOINT`?**
`ENTRYPOINT` defines the executable that always runs. `CMD` provides default arguments to `ENTRYPOINT` (or the default command if no `ENTRYPOINT`). `ENTRYPOINT` cannot be overridden without `--entrypoint` flag; `CMD` can be overridden by passing arguments to `docker run`.

**Q5. What is `.dockerignore` and why is it important?**
It tells Docker which files to exclude from the build context. Reduces image size, speeds up builds, and prevents sensitive files (.env, node_modules) from being included in the image.

**Q6. What is a Docker layer and how does layer caching work?**
Each instruction in a Dockerfile creates a layer. Docker caches layers and reuses them if the instruction and its inputs haven't changed. Copy `package.json` before source code so dependency installation is cached unless dependencies change.

**Q7. How do you run a container as a non-root user?**
```dockerfile
RUN addgroup -g 1001 appgroup && adduser -u 1001 -S appuser -G appgroup
USER appuser
```
This is a security best practice — root in a container can be root on the host if container escapes.

**Q8. What is a Docker health check?**
```dockerfile
HEALTHCHECK --interval=30s --timeout=10s --retries=3 \
  CMD curl -f http://localhost:3000/health || exit 1
```
Docker monitors container health and marks it `healthy`/`unhealthy`. Kubernetes uses its own probes instead.

**Q9. What is the difference between `COPY` and `ADD`?**
`COPY` copies files from build context to image. `ADD` does the same but also supports URLs and auto-extracts tar archives. Best practice: use `COPY` unless you specifically need `ADD` features.

**Q10. How do you reduce Docker image size?**
Use Alpine base images, multi-stage builds, `.dockerignore`, combine RUN commands with `&&`, remove package manager caches (`rm -rf /var/cache/apk/*`), and use `npm ci --production`.

**Q11. What is Docker Compose?**
A tool for defining and running multi-container applications using a `docker-compose.yml` file. Useful for local development with multiple services (app + database + cache).

**Q12. What is the difference between `docker stop` and `docker kill`?**
`docker stop` sends SIGTERM (graceful shutdown, waits 10s then SIGKILL). `docker kill` sends SIGKILL immediately. Always prefer `docker stop` for graceful shutdown.

**Q13. What is `dumb-init` and why use it?**
A minimal init system for containers. Node.js (and most apps) don't handle SIGTERM properly as PID 1. `dumb-init` acts as PID 1, forwards signals correctly, and reaps zombie processes.

**Q14. How do you pass environment variables to a container?**
`docker run -e KEY=VALUE` or `docker run --env-file .env`. In Kubernetes, use `env:` in the pod spec or `envFrom:` with a ConfigMap/Secret.

**Q15. What is Docker Hub?**
Docker's public container registry. You push images with `docker push username/image:tag` and pull with `docker pull`. Supports public and private repositories.

**Q16. What is the difference between `docker exec` and `docker attach`?**
`docker exec` runs a new process inside a running container (e.g., `docker exec -it container sh`). `docker attach` connects to the container's main process stdin/stdout.

**Q17. How do you inspect a Docker image's layers?**
`docker history IMAGE_NAME` shows layers and their sizes. `docker inspect IMAGE_NAME` shows full metadata including environment variables, entrypoint, and labels.

**Q18. What is a Docker registry vs Docker Hub?**
A registry is any server that stores Docker images (Docker Hub, AWS ECR, GCR, self-hosted). Docker Hub is the default public registry operated by Docker Inc.

**Q19. How do you tag a Docker image?**
`docker tag SOURCE_IMAGE:TAG TARGET_IMAGE:TAG`
Example: `docker tag myapp:latest myuser/myapp:1.0.0`

**Q20. What is `docker system prune`?**
Removes all stopped containers, unused networks, dangling images, and build cache. Add `-a` to also remove unused images. Frees disk space on CI/CD servers.

---

## Kubernetes Interview Questions (20)

**Q1. What is Kubernetes and what problem does it solve?**
Kubernetes (K8s) is a container orchestration platform. It automates deployment, scaling, self-healing, load balancing, and rolling updates of containerized applications across a cluster of machines.

**Q2. What is the difference between a Pod, Deployment, and ReplicaSet?**
- **Pod**: Smallest deployable unit, runs one or more containers
- **ReplicaSet**: Ensures N copies of a Pod are always running
- **Deployment**: Manages ReplicaSets, enables rolling updates and rollbacks

**Q3. What is a Namespace in Kubernetes?**
A logical partition of a cluster. Allows multiple teams/projects to share a cluster with isolated resources, RBAC policies, and resource quotas. Default namespaces: `default`, `kube-system`, `kube-public`.

**Q4. What is the difference between a Liveness and Readiness probe?**
- **Liveness**: Is the container alive? If it fails, Kubernetes restarts the container.
- **Readiness**: Is the container ready to serve traffic? If it fails, the pod is removed from the Service endpoints (no traffic sent to it).

**Q5. What is a ConfigMap?**
A Kubernetes object that stores non-sensitive configuration data as key-value pairs. Injected into pods as environment variables or mounted as files. Decouples configuration from container images.

**Q6. What is a Secret in Kubernetes?**
Similar to ConfigMap but for sensitive data (passwords, tokens, keys). Data is base64-encoded (not encrypted by default). Use external secret managers (Vault, AWS Secrets Manager) for production.

**Q7. What is a Rolling Update strategy?**
Kubernetes gradually replaces old pods with new ones. `maxSurge: 1` allows 1 extra pod during update. `maxUnavailable: 0` ensures no downtime. Old pods are terminated only after new ones pass readiness probes.

**Q8. How do you rollback a Kubernetes deployment?**
```bash
kubectl rollout undo deployment/myapp -n namespace
# To a specific revision:
kubectl rollout undo deployment/myapp --to-revision=3 -n namespace
```

**Q9. What is a Service in Kubernetes?**
A stable network endpoint that load-balances traffic to a set of pods. Types: ClusterIP (internal), NodePort (external via node IP), LoadBalancer (cloud LB), ExternalName (DNS alias).

**Q10. What is an Ingress?**
An API object that manages external HTTP/HTTPS access to services. Requires an Ingress Controller (Nginx, Traefik). Provides host-based routing, path-based routing, and TLS termination.

**Q11. What are resource requests and limits?**
- **Requests**: Minimum resources guaranteed to the container (used for scheduling)
- **Limits**: Maximum resources the container can use (enforced by cgroups)
Setting both prevents resource starvation and ensures fair scheduling.

**Q12. What is `kubectl describe` used for?**
Shows detailed information about a Kubernetes resource including events, conditions, and configuration. Essential for troubleshooting: `kubectl describe pod POD_NAME -n namespace`.

**Q13. What is a DaemonSet?**
Ensures one pod runs on every node (or selected nodes). Used for node-level services like log collectors (Fluentd), monitoring agents (Prometheus node-exporter), or network plugins.

**Q14. What is a StatefulSet?**
Like a Deployment but for stateful applications (databases). Provides stable network identities, ordered deployment/scaling, and persistent storage per pod. Used for MySQL, Cassandra, Kafka.

**Q15. What is Minikube?**
A tool that runs a single-node Kubernetes cluster locally for development and testing. Supports multiple drivers (Docker, VirtualBox, Hyper-V). Not for production use.

**Q16. How does Kubernetes handle self-healing?**
If a pod crashes, the ReplicaSet controller creates a new one. If a node fails, pods are rescheduled to healthy nodes. Liveness probes restart unhealthy containers automatically.

**Q17. What is `kubectl port-forward`?**
Forwards a local port to a port on a pod or service: `kubectl port-forward service/myapp 8080:80 -n namespace`. Useful for local testing without exposing a NodePort.

**Q18. What is a HorizontalPodAutoscaler (HPA)?**
Automatically scales the number of pod replicas based on CPU/memory usage or custom metrics. Example: scale from 3 to 10 replicas when CPU > 70%.

**Q19. What is the difference between `kubectl apply` and `kubectl create`?**
`kubectl create` creates a resource (fails if it already exists). `kubectl apply` creates or updates a resource based on the manifest (idempotent). Always use `apply` in CI/CD pipelines.

**Q20. What is a PersistentVolume (PV) and PersistentVolumeClaim (PVC)?**
PV is a piece of storage provisioned in the cluster. PVC is a request for storage by a pod. The cluster binds a PVC to a matching PV. Used for databases and stateful applications that need data to survive pod restarts.

---

## CI/CD Interview Questions (20)

**Q1. What is CI/CD?**
CI (Continuous Integration) = automatically build and test code on every commit. CD (Continuous Delivery) = automatically deploy to staging after CI passes. CD (Continuous Deployment) = automatically deploy to production without manual approval.

**Q2. What is the difference between Continuous Delivery and Continuous Deployment?**
Continuous Delivery requires a manual approval step before production deployment. Continuous Deployment is fully automated — every passing build goes to production automatically.

**Q3. What is a pipeline in CI/CD?**
A series of automated stages that code passes through from commit to deployment. Each stage must pass before the next runs. Provides fast feedback and ensures quality gates.

**Q4. What is a build artifact?**
The output of a build process — compiled binary, JAR file, Docker image, or npm package. Artifacts are versioned and stored in artifact repositories (Nexus, Artifactory, Docker Hub).

**Q5. What is a quality gate?**
A threshold that code must meet before proceeding in the pipeline. Examples: test coverage > 80%, zero critical security vulnerabilities, no code smells above a threshold.

**Q6. What is the "shift left" principle in DevOps?**
Moving testing, security scanning, and quality checks earlier in the development process (closer to the developer). Catches issues when they're cheapest to fix, rather than in production.

**Q7. What is a blue-green deployment?**
Running two identical production environments (blue = current, green = new). Traffic is switched from blue to green instantly. Rollback = switch traffic back to blue. Zero downtime, but requires double the infrastructure.

**Q8. What is a canary deployment?**
Gradually routing a small percentage of traffic (e.g., 5%) to the new version while the rest goes to the old version. Monitor metrics, then gradually increase traffic. Reduces blast radius of bad deployments.

**Q9. What is a feature flag?**
A technique to enable/disable features at runtime without deploying new code. Allows deploying code that's "dark" (deployed but not active) and activating it for specific users or percentages.

**Q10. What is idempotency in CI/CD?**
Running the same pipeline multiple times produces the same result. `kubectl apply` is idempotent. `kubectl create` is not. Idempotent pipelines are safe to re-run on failure.

**Q11. What is a webhook?**
An HTTP callback that notifies a service when an event occurs. GitHub sends a webhook to Jenkins when code is pushed, triggering the pipeline automatically.

**Q12. What is the purpose of a `.gitignore` file in CI/CD?**
Prevents committing files that shouldn't be in version control (node_modules, .env, build artifacts). Keeps the repository clean and prevents secrets from being accidentally committed.

**Q13. What is semantic versioning (SemVer)?**
`MAJOR.MINOR.PATCH` — 1.0.0. MAJOR = breaking changes, MINOR = new features (backward compatible), PATCH = bug fixes. Used for Docker image tags and release management.

**Q14. What is a rollback strategy?**
A plan to revert to a previous working version when a deployment fails. In Kubernetes: `kubectl rollout undo`. In Docker: re-deploy the previous image tag. In Jenkins: trigger rollback in `post { failure {} }`.

**Q15. What is infrastructure as code (IaC)?**
Managing infrastructure (servers, networks, databases) using code files (Terraform, CloudFormation, Ansible). Version-controlled, repeatable, and auditable. Kubernetes YAML files are a form of IaC.

**Q16. What is the difference between a build trigger and a scheduled trigger?**
Build trigger = pipeline runs when an event occurs (code push, PR, webhook). Scheduled trigger = pipeline runs on a cron schedule (nightly builds, weekly security scans).

**Q17. What is artifact versioning and why is it important?**
Tagging build outputs with unique identifiers (version + build number + git commit). Enables traceability (which code is in production), rollback (deploy a specific version), and auditability.

**Q18. What is a smoke test in CI/CD?**
A quick sanity check after deployment to verify the application is running and basic functionality works. Not exhaustive — just confirms the deployment didn't break everything. Example: `curl /health` returns 200.

**Q19. What is the difference between unit tests, integration tests, and end-to-end tests?**
- **Unit**: Test individual functions in isolation (fast, no external dependencies)
- **Integration**: Test how components work together (database, API calls)
- **E2E**: Test the full user journey through the real system (slowest, most realistic)

**Q20. What is GitOps?**
A CI/CD approach where the desired state of infrastructure and applications is stored in Git. A GitOps operator (ArgoCD, Flux) continuously reconciles the cluster state with the Git repository. Git is the single source of truth.

---

## Git Interview Questions (20)

**Q1. What is the difference between `git merge` and `git rebase`?**
`merge` creates a merge commit preserving full history. `rebase` replays commits on top of another branch, creating a linear history. Use merge for feature branches; use rebase for keeping feature branches up-to-date with main.

**Q2. What is `git cherry-pick`?**
Applies a specific commit from one branch to another: `git cherry-pick COMMIT_HASH`. Useful for applying a hotfix to multiple branches without merging everything.

**Q3. What is the difference between `git reset` and `git revert`?**
`reset` moves the HEAD pointer backward (rewrites history — dangerous on shared branches). `revert` creates a new commit that undoes a previous commit (safe for shared branches).

**Q4. What is a detached HEAD state?**
When HEAD points directly to a commit instead of a branch. Happens when you `git checkout COMMIT_HASH`. Any commits made won't belong to a branch and can be lost. Fix: `git checkout -b new-branch`.

**Q5. What is `git stash`?**
Temporarily saves uncommitted changes without committing them: `git stash`. Restore with `git stash pop`. Useful when you need to switch branches with a dirty working directory.

**Q6. What is the difference between `git fetch` and `git pull`?**
`fetch` downloads remote changes but doesn't merge them. `pull` = `fetch` + `merge`. Use `fetch` to review changes before merging: `git fetch origin; git diff origin/main`.

**Q7. What is a Git tag?**
A named reference to a specific commit. Lightweight tags are just pointers. Annotated tags (`git tag -a v1.0.0 -m "message"`) include metadata. Used for marking releases.

**Q8. What is `git bisect`?**
A binary search tool to find which commit introduced a bug: `git bisect start`, mark commits as good/bad, Git checks out the middle commit. Efficient for finding regressions.

**Q9. What is the Gitflow workflow?**
A branching model with: `main` (production), `develop` (integration), `feature/*` (new features), `release/*` (release prep), `hotfix/*` (production fixes). Structured but complex.

**Q10. What is a Pull Request (PR)?**
A request to merge a feature branch into the main branch. Enables code review, discussion, and CI checks before merging. Also called Merge Request (MR) in GitLab.

**Q11. What is `git reflog`?**
A log of all HEAD movements, including resets and rebases. Allows recovering "lost" commits: `git reflog` → find the commit hash → `git checkout HASH`.

**Q12. What is a `.gitignore` file?**
Specifies files and patterns that Git should not track. Supports wildcards (`*.log`), directories (`node_modules/`), and negation (`!important.log`).

**Q13. What is the difference between `git clone` and `git fork`?**
`clone` creates a local copy of a repository. `fork` creates a server-side copy under your account (GitHub feature, not Git). Forks are used for contributing to projects you don't own.

**Q14. What is `git blame`?**
Shows who last modified each line of a file and in which commit: `git blame filename`. Useful for understanding why code was written a certain way.

**Q15. What is a merge conflict and how do you resolve it?**
Occurs when two branches modify the same lines differently. Git marks conflicts with `<<<<<<<`, `=======`, `>>>>>>>`. Manually edit the file to keep the correct version, then `git add` and `git commit`.

**Q16. What is `git log --oneline --graph`?**
Displays a compact, visual representation of the commit history with branch topology. Useful for understanding branching and merging history.

**Q17. What is the difference between `origin` and `upstream`?**
`origin` = your fork or the repository you cloned. `upstream` = the original repository you forked from. Convention when contributing to open-source projects.

**Q18. What is a commit message convention?**
Conventional Commits: `type(scope): description`. Types: `feat`, `fix`, `docs`, `style`, `refactor`, `test`, `chore`. Enables automated changelog generation and semantic versioning.

**Q19. What is `git submodule`?**
A way to include one Git repository inside another. The parent repo stores a reference to a specific commit of the submodule. Used for shared libraries or dependencies.

**Q20. How do you undo the last commit without losing changes?**
`git reset --soft HEAD~1` — undoes the commit but keeps changes staged.
`git reset --mixed HEAD~1` — undoes the commit and unstages changes (default).
`git reset --hard HEAD~1` — undoes the commit and discards all changes (destructive).

---

## DevOps Interview Questions (20)

**Q1. What is DevOps?**
A culture and set of practices that combines software development (Dev) and IT operations (Ops). Goal: shorten the development lifecycle, deliver features faster, and maintain high software quality through automation, collaboration, and continuous feedback.

**Q2. What is the difference between DevOps and Agile?**
Agile is a software development methodology focused on iterative delivery and collaboration. DevOps extends Agile principles to include operations, focusing on automation, deployment, and monitoring. They complement each other.

**Q3. What is Infrastructure as Code (IaC)?**
Managing and provisioning infrastructure through machine-readable configuration files instead of manual processes. Tools: Terraform, Ansible, CloudFormation. Benefits: version control, repeatability, consistency.

**Q4. What is the "Three Ways" of DevOps?**
1. **Flow**: Optimize the flow of work from Dev to Ops to customer (reduce batch sizes, eliminate waste)
2. **Feedback**: Create fast feedback loops at every stage
3. **Continual Learning**: Foster a culture of experimentation and learning from failures

**Q5. What is observability in DevOps?**
The ability to understand the internal state of a system from its external outputs. Three pillars: **Metrics** (Prometheus), **Logs** (ELK Stack), **Traces** (Jaeger). Enables proactive issue detection.

**Q6. What is a microservices architecture?**
An architectural style where an application is built as a collection of small, independently deployable services. Each service has a single responsibility, its own database, and communicates via APIs. Enables independent scaling and deployment.

**Q7. What is the difference between horizontal and vertical scaling?**
**Vertical scaling** = add more CPU/RAM to existing servers (scale up). **Horizontal scaling** = add more servers/pods (scale out). Horizontal scaling is preferred for cloud-native applications.

**Q8. What is a service mesh?**
An infrastructure layer for service-to-service communication. Provides traffic management, mutual TLS, observability, and circuit breaking without changing application code. Examples: Istio, Linkerd.

**Q9. What is a container registry?**
A storage and distribution system for Docker images. Examples: Docker Hub, AWS ECR, Google GCR, Harbor (self-hosted). Images are pushed after build and pulled during deployment.

**Q10. What is the principle of least privilege?**
Grant only the minimum permissions necessary to perform a task. In containers: run as non-root. In Kubernetes: use RBAC with minimal permissions. In AWS: use IAM roles with specific policies.

**Q11. What is a load balancer?**
Distributes incoming traffic across multiple servers/pods to prevent overload and ensure high availability. Types: Layer 4 (TCP/UDP), Layer 7 (HTTP/HTTPS). Kubernetes Service and Ingress provide load balancing.

**Q12. What is a health check and why is it important?**
An endpoint or command that reports whether a service is healthy. Kubernetes uses liveness/readiness probes. Load balancers use health checks to route traffic only to healthy instances. Enables self-healing.

**Q13. What is the difference between stateful and stateless applications?**
**Stateless**: Each request is independent; no session data stored on the server. Easy to scale horizontally. **Stateful**: Maintains session/state between requests. Harder to scale; requires sticky sessions or external state storage.

**Q14. What is a reverse proxy?**
A server that sits in front of backend servers and forwards client requests to them. Provides load balancing, SSL termination, caching, and security. Examples: Nginx, HAProxy, Traefik.

**Q15. What is the CAP theorem?**
In a distributed system, you can only guarantee two of three: **Consistency** (all nodes see the same data), **Availability** (every request gets a response), **Partition tolerance** (system works despite network failures). Most distributed systems choose CP or AP.

**Q16. What is a circuit breaker pattern?**
Prevents cascading failures in microservices. If a service fails repeatedly, the circuit "opens" and requests fail fast instead of waiting for timeout. After a cooldown, it tries again. Implemented by Hystrix, Resilience4j, Istio.

**Q17. What is GitOps?**
Using Git as the single source of truth for infrastructure and application configuration. Changes are made via pull requests; an operator (ArgoCD, Flux) automatically syncs the cluster to match the Git state.

**Q18. What is a deployment pipeline vs a release pipeline?**
**Deployment pipeline**: Automates building, testing, and deploying to environments. **Release pipeline**: Manages the release process including approvals, change management, and communication. Often used together.

**Q19. What is mean time to recovery (MTTR)?**
The average time to restore service after a failure. A key DevOps metric. Reduced by automation, good monitoring, runbooks, and practiced incident response. Target: minutes, not hours.

**Q20. What is a post-mortem (blameless post-mortem)?**
A structured review after an incident to understand what happened, why, and how to prevent recurrence. "Blameless" means focusing on systems and processes, not individuals. Produces action items to improve reliability.
