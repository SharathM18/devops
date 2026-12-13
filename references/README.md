## Workflow Event Triggers

- ### Repository Events with filter and activity types (`push`, `pull_request`)

  ```yaml
  on:
    push:
      branches:
        - "develop"
        - "feature/*"

      paths:
        - "app/**"
        - "docker/**"
        - ".github/workflows/**"
  ```

  ```yaml
  on:
    pull_request:
      branches:
        - "main"

      types:
        - opened
        - synchronize
        - reopened
        - closed
        - ready_for_review

      paths:
        - "app/**"
        - "docker/**"
        - ".github/workflows/**"
  ```

- ### Scheduled/ CRON Triggers (`schedule`)

  _GitHub officially supports a minimum scheduling interval of **5 minutes** for scheduled workflows._

  ```yaml
  on:
    schedule:
      - cron: "0 5 * * *" # Runs every day at 5:00 AM UTC
  ```

- ### Manual Triggers form UI (`workflow_dispatch`)

  _Manual workflows are commonly used for production deployments, rollback operations, disaster recovery procedures, maintenance activities, infrastructure changes, and other operational workflows that require human oversight before execution._

  ```yaml
  on:
    workflow_dispatch:
      inputs:
        environment:
          description: Deployment Environment
          required: true
          type: choice
          default: dev
          options:
            - dev
            - qa
            - prod
  ```

  ```yaml
  on:
    workflow_dispatch: # Only manual trigger without inputs
  ```

  **Other types of inputs usages**

  ```yaml
  on:
    workflow_call:
      inputs:
        application_name:
          required: true
          type: string

        run_security_scan:
          required: true
          type: boolean

        replicas:
          required: true
          type: number
  ```

  A **calling workflow** can then invoke the reusable workflow:

  ```yaml
  jobs:
    deploy:
      uses: ./.github/workflows/deploy.yaml
      with:
        application_name: payment-service
        run_security_scan: true
        replicas: 5
  ```

- ### Cross-Workflow Triggers (`workflow_call`)

  ```yaml
  name: Reusable Workflow

  on:
    workflow_call:
      inputs:
        message:
          type: string
          required: true
        demo_vvar:
          type: number
          required: true

      secrets:
        TOKEN:
          required: true
        API_KEY:
          required: true
  ```

  ```yaml
  name: Caller Workflow

  on:
    push:
      branches: ["main"]

  jobs:
    call-reusable:
      uses: ./.github/workflows/reusable.yml
      with: # Passes normal values (inputs)
        message: "Hello from the caller"
        demo_vvar: 12
      secrets: # Passes secrets securely
        TOKEN: ${{ secrets.MY_TOKEN }}
        API_KEY: ${{ secrets.MY_API_KEY }}
  ```

- ### Chaining workflow triggers (`workflow_run`)

  _Triggered when another workflow finishes_

  | Type            | When it triggers                       | Use case                     |
  | --------------- | -------------------------------------- | ---------------------------- |
  | **requested**   | Immediately when A is requested/ start | Pre-setup or parallel work   |
  | **in_progress** | When A starts execution                | Monitoring or preparing logs |
  | **completed**   | When A finishes                        | Deploy, notify, next jobs    |

  ```yaml
  name: Tests

  on:
    push:
      branches: ["main"]

  jobs:
    run-tests:
      runs-on: ubuntu-latest
      steps:
        - run: echo "Running tests..."
  ```

  ```yaml
  name: Deploy After Tests

  on:
    workflow_run:
      workflows: ["Tests"] # Name of Workflow
      types: [completed]

  jobs:
    deploy:
      if: ${{ github.event.workflow_run.conclusion == 'success' }} # Only on success
      runs-on: ubuntu-latest

      steps:
        - run: echo "Tests passed... Starting deployment..."
  ```

## Concurrency

```yaml
# Cancel previous run for same PR when new commit is pushed.
concurrency:
  concurrency:
  group: concurrency-${{ github.ref_name }}
  cancel-in-progress: true
```

## Outputs

Sharing the values between the **steps, jobs, reusable workflows.**

- ### Type 1: Step Outputs

  ```yaml
  jobs:
    release-job:
      steps:
        - name: Generate Release Version
          id: version
          run: |
            echo "release_version=v1.0.1" >> $GITHUB_OUTPUT

        - name: Display Release Version
          run: |
            echo "${{ steps.version.outputs.release_version }}"
  ```

- ### Type 2: Job Outputs

  ```yaml
  jobs:
    deploy-job:
      steps:
        - name: Deploy Application
          id: deploy
          run: |
            echo "deployment_url=https://cwvj-demo.com" >> $GITHUB_OUTPUT

      outputs:
        deployment_url: ${{ steps.deploy.outputs.deployment_url }}

    notify-job:
      needs:
        - deploy-job
      steps:
        - name: Send Notification
          run: |
            echo "${{ needs.deploy-job.outputs.deployment_url }}"
  ```

- ### Type 3: Reusable Workflow Outputs

  **Reusable Workflow:**

  ```yaml
  on:
    workflow_call:
      outputs:
        deployment_url:
          value: ${{ jobs.deploy-job.outputs.deployment_url }}

  jobs:
    deploy-job:
      runs-on: ubuntu-latest
      steps:
        - name: Deploy Application
          id: deploy
          run: |
            echo "deployment_url=https://cwvj-demo.com" >> $GITHUB_OUTPUT

      outputs:
        deployment_url: ${{ steps.deploy.outputs.deployment_url }}
  ```

  **Calling Workflow:**

  ```yaml
  jobs:
  deploy-job:
  uses: ./.github/workflows/deploy.yml

  notify-job:
  needs:
    - deploy-job
  runs-on: ubuntu-latest
  steps:
    - run: |
        echo "${{ needs.deploy-job.outputs.deployment_url }}"
  ```

## GitHub Actions Environments

Provide Environment Variables, Environment Secrets, Deployment Protection Rules, Deployment History, and other environment-specific capabilities before the job executes.

[example/.github/workflows/environments-demo.yaml]()

## Custom Actions

1. ### Composite Actions: Implemented entirely using yaml

   [example/.github/actions/docker-build-push]() <br>
   [example/.github/workflows/build-information-demo.yml]()

2. ### JavaScript Action: Implemented entirely using JavaScript / TypeScript

   [example/.github/actions/workflow-summary]() <br>
   [example/.github/workflows/javascript-action-demo.yaml]()

3. ### Docker Action: Implemented entirely using Docker Container

   [example/.github/actions/docker-system-info]() <br>
   [example/.github/workflows/docker-action-demo.yaml]()

## Matrix Strategy: Parallelisation

```yaml
jobs:
  test-job:
    strategy:
      matrix:
        os: [ubuntu-latest, windows-latest, macos-latest]
        python-version: ["3.11", "3.12", "3.13"]

    runs-on: ${{ matrix.os }}

    steps:
      - name: Setup Python
        uses: actions/setup-python@v6
        with:
          python-version: ${{ matrix.python-version }}

      - name: Run Tests
        run: pytest
```
