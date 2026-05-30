# Contributing to DevOps Dashboard

Thank you for your interest in contributing!

## Development Setup

```bash
# Clone the repo
git clone https://github.com/YOUR_USERNAME/devops-dashboard.git
cd devops-dashboard

# Install dependencies
cd app && npm install

# Run tests
npm test

# Start locally
npm start
```

## Branch Naming

| Type | Pattern | Example |
|---|---|---|
| Feature | `feature/description` | `feature/add-prometheus-metrics` |
| Bug fix | `fix/description` | `fix/health-endpoint-timeout` |
| Docs | `docs/description` | `docs/update-setup-guide` |
| CI/CD | `ci/description` | `ci/add-trivy-scan` |

## Commit Message Format

Follow [Conventional Commits](https://www.conventionalcommits.org/):

```
type(scope): short description

feat(api): add /api/metrics endpoint
fix(docker): correct non-root user permissions
docs(readme): update kubernetes setup steps
ci(jenkins): add trivy security scan stage
```

## Pull Request Process

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/my-feature`
3. Make your changes
4. Run tests: `npm test`
5. Commit: `git commit -m "feat: add my feature"`
6. Push: `git push origin feature/my-feature`
7. Open a Pull Request against `main`

## Code Standards

- All tests must pass before merging
- New features need corresponding tests
- No secrets or credentials in code
- Docker image must build successfully
- Kubernetes manifests must pass `--dry-run=client`
