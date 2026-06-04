# CI Application Pipeline

## [Custom Scripts](../custom-scripts)

1. How to Get SHA for Any GitHub Action: [get-github-action-sha.sh](../custom-scripts/get-github-action-sha.sh)

## Tools Setup

### Decision rules for tools setup

| Decision scenario                                                          | Use this                |
| -------------------------------------------------------------------------- | ----------------------- |
| Tool's official action is maintained by the same team that builds the tool | Action Wrapper with SHA |
| Tool talks to a remote server (SonarQube, AWS)                             | Action Wrapper with SHA |
| Tool needs complex auth or environment setup                               | Action Wrapper with SHA |
| Tool's does't have official action wrapper and It's lightweight ops.       | Binary                  |
| Tool is already in node_modules or pip                                     | Binary (run directly)   |
| Tool has heavy Java/complex runtime deps                                   | Docker                  |

### Tools Summary Table

| CI Steps                                | Python                        | Node.js              | Java                 | Binary | Docker | Action Wrapper |
| --------------------------------------- | ----------------------------- | -------------------- | -------------------- | ------ | ------ | -------------- |
| secret-scan                             | Gitleaks, TruffleHog          | Gitleaks, TruffleHog | Gitleaks, TruffleHog | ✅     |
| static-analysis: SCA                    | Trivy                         | Trivy                | Trivy                | ✅     |
| static-analysis: SAST                   | SonarQube                     | SonarQube            | SonarQube            |        |        | ✅             |
| static-analysis: Code linitng           | Ruff (flake8 + isort + black) | ESLint               |                      | ✅     |
| static-analysis: Dockerfile linting     | Hadolint                      | Hadolint             | Hadolint             | ✅     |
| testing                                 | Pytest                        | Jest                 |
| container-build-and-scan: Image Scan    | Trivy                         | Trivy                | Trivy                | ✅     |
| container-build-and-scan: Generate SBOM | Syft (SBOM)                   | Syft (SBOM)          | Syft (SBOM)          | ✅     |
| container-build-and-scan: Image Signing | Cosign                        | Cosign               | Cosign               |        |        | ✅             |
| update-dev-manifest                     |                               |
| report-summary                          |                               |

## Pipeline Artifacts Structured (SST)

Create and copy the Artifacts table to: `.github/PIPELINE-ARTIFACTS.md`

| Artifact Name            | Uploaded By              | Contents                    | Retention |
| ------------------------ | ------------------------ | --------------------------- | --------- |
| gitleaks-security-report | reusable-secret-scan     | gitleaks.sarif              | 90 days   |
| trivy-fs-report          | reusable-static-analysis | trivy-fs.json               | 90 days   |
| test-results             | reusable-testing         | test-result.xml             | 90 days   |
| coverage                 | reusable-testing         | lcov.info                   | 90 days   |
| test-results             | reusable-testing         | test-result-unit.xml        | 90 days   |
|                          |                          | test-result-integration.xml | 90 days   |
| trivy-image-report       | reusable-docker          | trivy-image.json            | 90 days   |
| sbom-reports             | reusable-docker          | sbom.spdx.json              | 365 days  |
|                          |                          | sbom.cyclonedx.json         | 365 days  |

## Reusable Testing

```
- < 3 minutes → no matrix, single job
- 3-8 minutes → consider matrix [unit, integration]
- 8-20 minutes → matrix [unit, integration, e2e]
- .> 20 minutes → matrix + also optimize test suite itself
```

<details>
<summary>Python Testing Without Matrix</summary>

- [without-matrix-reusable-static-analysis.yaml](python/.github/workflows/without-matrix-reusable-static-analysis.yaml)
- [without-matrix-reusable-testing.yaml](python/.github/workflows/without-matrix-reusable-testing.yaml)

```
tests/
├── unit/              → fast, no external deps, run always
│   ├── test_users.py
│   └── test_items.py
└── integration/       → slower, needs running app/db
    └── test_api.py

# Commands:
pytest
```

```
# FINAL STRUCTURE (without Matrix)
workspace/
├── app/
├── tests/
├── sonar-project.properties
│
└── artifacts/
    ├── coverage/
    │   └── lcov.info
    │
    └── test-results/
        └── test-result.xml
```

</details>

<details>
<summary>Python Testing With Matrix</summary>

- [reusable-testing.yaml](python/.github/workflows/reusable-testing.yaml)
- [reusable-static-analysis.yaml](python/.github/workflows/reusable-static-analysis.yaml)

```
tests/
├── unit/              → fast, no external deps, run always
│   ├── test_users.py
│   └── test_items.py
└── integration/       → slower, needs running app/db
    └── test_api.py


# Matrix strategy
matrix:
  test-group: [unit, integration]

# Commands:
pytest tests/unit/          # machine 1
pytest tests/integration/   # machine 2
```

Instead Use `pytest markers` method

```
# Mark tests directly in code
@pytest.mark.unit
def test_create_user(): ...

@pytest.mark.integration
def test_api_endpoint(): ...

# Run by marker — cleaner than folder split
pytest -m unit
pytest -m integration
```

Verdict: Use folder split for simplicity. Use markers if tests are mixed across files.

```
# FINAL STRUCTURE (with Matrix)

workspace/
├── artifacts/
│   ├── coverage-unit/
│   │   └── lcov.info
│   │
│   ├── coverage-integration/
│   │   └── lcov.info
│   │
│   ├── test-results-unit/
│   │   └── test-result.xml
│   │
│   └── test-results-integration/
│       └── test-result.xml
│
├── coverage/
│   └── lcov.info
│
└── test-results/
    ├── unit.xml
    └── integration.xml
```

</details>

<details>
<summary>Node.js Testing Without Matrix</summary>
</details>

<details>
<summary>Node.js Testing Without Matrix</summary>

```

DevOps says: "Put unit tests in src/**/\*.test.js"
DevOps says: "Put integration tests in tests/integration/**/\*.test.js"
Dev does: Writes tests in those folders
Pipeline: Automatically picks up based on folder path

```

What DevOps engineer sets up in `package.json`:

```json
{
  "scripts": {
    "test": "jest",
    "test:unit": "jest src/unit --coverage",
    "test:integration": "jest src/integration --coverage",
    "test:e2e": "jest tests/e2e"
  }
}
    "test:e2e": "jest tests/e2e"
  }
}
```

What developers do:

```

They just write tests and put them in the right folder.
They never touch the pipeline.

src/
├── user/
│ ├── user.service.js
│ └── user.service.test.js ← developer puts unit test here
tests/
└── integration/
    └── user-api.test.js ← developer puts integration test here
```

</details>

## [Reusable Docker](.github/workflows/reusable-docker.yaml)

<details>
<summary>Auth and Login</summary>

### Docker Hub

```
# Auth: not separate — login handles it directly
# No OIDC needed — Docker Hub uses username + token

# Login:
- uses: docker/login-action@v3
  with:
    username: ${{ secrets.DOCKERHUB_USERNAME }}
    password: ${{ secrets.DOCKERHUB_TOKEN }}
```

</details>

<details>
<summary>Image Reference Format</summary>

```
AWS ECR:
  REGISTRY   = 123456789.dkr.ecr.us-east-1.amazonaws.com
  REPOSITORY = user-svc
  Result     = 123456789.dkr.ecr.us-east-1.amazonaws.com/user-svc:v1.3.0

Docker Hub:
REGISTRY = docker.io
REPOSITORY = sharathm18/user-svc
Result = docker.io/sharathm18/user-svc:v1.3.0

Nexus:
REGISTRY = nexus.yourcompany.com
REPOSITORY = user-svc
Result = nexus.yourcompany.com/user-svc:v1.3.0

GCP Artifact Registry:
REGISTRY = us-central1-docker.pkg.dev/my-project/my-repo
REPOSITORY = user-svc
Result = us-central1-docker.pkg.dev/my-project/my-repo/user-svc:v1.3.0

GitHub GHCR:
REGISTRY = ghcr.io/sharathm18
REPOSITORY = user-svc
Result = ghcr.io/sharathm18/user-svc:v1.3.0

```

</details>

<details>
<summary>Cosign Verification</summary>

```
How to get your image SHA:

docker inspect 123456789.dkr.ecr.us-east-1.amazonaws.com/user-svc:v1.3.0 \
  --format '{{index .RepoDigests 0}}'

# Output:
# 123456789.dkr.ecr.us-east-1.amazonaws.com/user-svc@sha256:abc123def456...
#                                                                 ^^^^^^^^^^^^
#                                                                 paste this

https://search.sigstore.dev
Paste your image SHA → see all signatures recorded for it

Entry found:
Signed at: 2026-05-23T10:13:46Z
Repo: SharathM18/nodejs-app-repo
Workflow: prod-release.yml
Branch: main
Signer: token.actions.githubusercontent.com
```

</details>

## [Reusable Report Summary](python/.github/workflows/reusable-report-summary.yaml)

```

```
