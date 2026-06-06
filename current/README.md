# Current pipeline (baseline)

Mirrors today's shared-lib build behaviour so its timings are the "before" number.

What makes it slow (on purpose):
- `docker buildx build --no-cache` — every layer rebuilt from scratch, `uv sync` re-runs every time.
- A `docker system prune` / `buildx prune` step before the build — wipes any local layer cache.
- Snyk scans (SAST + SCA + container) run **inside the build job, sequentially** — they add to the critical path before deploy.

Flow: `build` -> `deploy` (ECS rolling update on Fargate).

The runnable copy lives at [../.github/workflows/current-pipeline.yml](../.github/workflows/current-pipeline.yml).
Edit there (or edit here and re-copy) — GitHub only runs workflows under `.github/workflows/`.
