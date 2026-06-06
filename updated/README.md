# Updated pipeline (plan 1 + 2)

Same app, same infra, same deploy — only the build changes.

- **Plan 1 — inline ECR cache:** `--cache-from type=registry,ref=:latest` + `--cache-to type=inline`, no `--no-cache`, no prune. The slow `uv sync` layer is reused when `app/pyproject.toml` is unchanged, so a code-only change builds in seconds.
- **Plan 2 — Snyk parallel:** scans moved to a separate `security-scan` job that runs alongside `build`. `deploy` only `needs: build`, so scans never block the deploy.
- **Plan 3 (content-hash skip):** intentionally NOT included in this POC.

Flow: `build` + `security-scan` (parallel) -> `deploy` (ECS rolling update).

The runnable copy lives at [../.github/workflows/updated-pipeline.yml](../.github/workflows/updated-pipeline.yml).

## How to see the cache win
1. Run `updated-pipeline` once (cold — populates `:latest` cache). Note build time.
2. Make a trivial change to [../app/src/poc_app/api.py](../app/src/poc_app/api.py) (NOT pyproject.toml), commit, push.
3. Run `updated-pipeline` again (warm). The `uv sync` layer is a cache hit — build is much faster.
4. Run `current-pipeline` on the same change — full rebuild every time. Compare the step-summary times.
