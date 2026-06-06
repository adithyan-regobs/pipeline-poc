# Deploy Pipeline POC

Compare two CI/CD pipelines side by side — the **current** baseline vs an
**updated** version with build caching — for a sample FastAPI app deployed to
ECS Fargate. Goal: measure how much the build cache (plan 1) and parallel Snyk
(plan 2) cut total pipeline time.

## Layout

```
app/        Shared sample app — heavy deps (pandas/numpy/boto3) + single-stage uv Dockerfile.
infra/      Shared Terraform — ECR, ECS Fargate cluster/service, ALB, IAM, CodeBuild runner.
current/    Baseline pipeline (no cache, prune, Snyk sequential) + README.
updated/    Plan 1+2 pipeline (inline cache, Snyk parallel) + README.
.github/workflows/   The RUNNABLE copies of both pipelines (GitHub only runs workflows here).
```

`current/` and `updated/` hold the canonical/readable copies; the files under
`.github/workflows/` are what actually execute. Keep them in sync.

## What differs between the two pipelines

| | current | updated |
|---|---|---|
| Docker build | `--no-cache` + prune | inline ECR cache, no prune |
| `uv sync` layer | rebuilt every run | reused when `pyproject.toml` unchanged |
| Snyk scans | inline, sequential, on critical path | separate parallel job, never blocks deploy |
| Deploy | ECS rolling (Fargate) | ECS rolling (Fargate) — identical |

Both build the same `app/` and deploy to the same ECS service. Run one at a time.

## One-time setup

1. **Push this folder to a new GitHub repo** (e.g. `deploy-pipeline-poc`).
2. **Create a GitHub -> AWS connection for the runner:** in the AWS console,
   Developer Tools -> Connections, create a CodeConnections connection to your
   GitHub org and authorize it. Copy its ARN.
   arn:aws:codeconnections:ap-southeast-1:597189966628:connection/6f7467a6-4f0c-4a89-8e1f-ee497209017f

3. **Provision infra:**
   ```bash
   cd infra
   cp terraform.tfvars.example terraform.tfvars   # fill in github_owner/repo + connection ARN
   terraform init
   terraform apply
   ```
4. **Wire the GitHub repo** (Settings -> Secrets and variables -> Actions):
   - Variable `AWS_DEPLOY_ROLE_ARN` = terraform output `gha_deploy_role_arn`.
   - (Optional) Secret `SNYK_TOKEN` to enable the Snyk steps. Without it they are skipped.
5. Confirm the `runs-on` label in both workflows matches terraform output
   `codebuild_runner_label` (default project name = `poc-pipeline-runner`).

## Run + compare

1. Actions tab -> run **Updated Pipeline** once (cold cache, seeds `:latest`).
2. Edit `app/src/poc_app/api.py` (a code-only change), commit, push.
3. Run **Updated Pipeline** again (warm cache) and **Current Pipeline** on the
   same commit.
4. Compare per-job durations (shown natively + in each run's step summary).
   - Updated build should be much faster on the warm run (deps layer cached).
   - Updated total should also gain from Snyk running in parallel.

## Notes / caveats

- The ECS service will not reach steady state until the **first** successful
  pipeline run pushes an image — the initial terraform task def points at a
  not-yet-existing `:latest`. Expected.
- Both pipelines share one ECS service; running them back-to-back just deploys
  different revisions. Don't run both at the same time.
- App URL after a successful deploy: terraform output `alb_url` (hit `/` and `/health`).
- Region defaults to `ap-south-1` (matches prod). Change via `infra/terraform.tfvars`
  AND the `AWS_REGION` env block in both workflow files if you switch regions.
- To tear down: `cd infra && terraform destroy` (ECR has `force_delete = true`).
