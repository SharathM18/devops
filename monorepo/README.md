# Monorepo

- this repo is contains a both react vite frontend and pragmatic modular monilith golang backend deployment workflow.

## Folder Structure

```
monorepo/
├── .github/
│   ├── CODEOWNERS
│   ├── pull_request_template.md
│   ├── actions/                             # Reusable internal composite actions
│   │   ├── setup-runtime/
│   │   │   └── action.yml                   # Parameterized Go/Java/Python/Node setup + cache
│   │   ├── secret-scan/
│   │   │   └── action.yml                   # Gitleaks scan + GitHub Security SARIF upload
│   │   ├── sonar-scan/
│   │   │   └── action.yml                   # SonarCloud analysis + Quality Gate check
│   │   └── docker-build-push/
│   │       └── action.yml                   # Cloud OIDC login, build, Trivy CVE scan, push
│   └── workflows/
│       ├── ci-pr-validation.yml             # Trigger: pull_request -> [development, main]
│       ├── cd-dev-deploy.yml                # Trigger: push -> development
│       └── cd-prod-promote.yml              # Trigger: push -> main (re-tags & deploys)
├── backend/
│   ├── src/
│   ├── tests/
│   ├── Dockerfile
│   └── sonar-project.properties             # projectKey=xyz-backend, sources=src
├── frontend/
│   ├── src/
│   ├── tests/
│   ├── Dockerfile
│   └── sonar-project.properties             # projectKey=xyz-frontend, sources=src
├── deploy/                                  # Used if deploying without external GitOps repo
│   ├── compose/
│   │   └── docker-compose.prod.yml
│   └── scripts/
│       └── deploy-vm.sh
├── .pre-commit-config.yaml                  # Local developer hook (gitleaks + basic lint)
├── release-please-config.json               # Automated SemVer version bump rules
└── .release-please-manifest.json            # Tracks current version (e.g., {".": "0.1.0"})
```

ignore below contents; until we build above

```
Organization Repositories (4-Repo Enterprise Model)
│
├── 1. github-actions/ (Central CI/CD Templates & Composite Actions)
│   └── .github/
│       ├── actions/
│       │   ├── setup-runtime/action.yml
│       │   ├── secret-scan/action.yml
│       │   ├── sonar-scan/action.yml
│       │   └── docker-build-push/action.yml   # Single place to change ECR/GAR/DockerHub
│       └── workflows/
│           ├── reusable-ci.yml                # Called via workflow_call by all N apps
│           └── reusable-cd-gitops.yml         # Updates image tag in infra-live via GitHub App
│
├── 2. infra-modules/ (Reusable Terraform / OpenTofu Blueprints — Versioned via Git Tags)
│   ├── vpc/
│   ├── eks-cluster/
│   ├── rds-postgres/
│   ├── ecr-registry/
│   └── iam-github-oidc/
│
├── 3. infra-live/ (Environment Infrastructure State + ArgoCD GitOps Manifests)
│   ├── terraform/                             # Provisioned by Infra/Platform Team
│   │   ├── dev/                               # Calls infra-modules?ref=v1.2.0 with dev sizing
│   │   └── prod/                              # Calls infra-modules?ref=v1.2.0 with prod sizing
│   └── gitops/                                # Watched continuously by ArgoCD
│       ├── argocd-apps/                       # ArgoCD Application & AppProject CRDs
│       │   ├── dev-apps.yaml
│       │   └── prod-apps.yaml
│       └── apps/
│           └── xyz/
│               ├── base/                      # Shared Helm chart or Kustomize base
│               └── overlays/
│                   ├── dev/
│                   │   └── values.yaml        # image.tag: "sha-a1b2c3d" (updated by Dev CD)
│                   └── prod/
│                       └── values.yaml        # image.tag: "v1.2.0" (updated by Prod CD)
│
└── 4. xyz/ (Application Monorepo — Repeated per Product/Service)
    ├── .github/
    │   ├── CODEOWNERS
    │   ├── pull_request_template.md
    │   └── workflows/
    │       └── pipeline.yml                   # Thin caller -> uses org/github-actions/...@v1
    ├── backend/
    │   ├── src/
    │   ├── Dockerfile
    │   └── sonar-project.properties
    ├── frontend/
    │   ├── src/
    │   ├── Dockerfile
    │   └── sonar-project.properties
    ├── .pre-commit-config.yaml
    ├── release-please-config.json
    └── .release-please-manifest.json
```
