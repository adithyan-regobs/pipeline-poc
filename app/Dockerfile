# syntax=docker/dockerfile:1

# Single-stage uv build — mirrors the structure of the real case-ingestion
# service so the cache behaviour observed here matches production.
ARG PYTHON_VERSION=3.12
FROM ghcr.io/astral-sh/uv:python${PYTHON_VERSION}-bookworm-slim AS base

ENV PYTHONUNBUFFERED=1

ARG UID=10001
RUN adduser \
    --disabled-password \
    --gecos "" \
    --home "/app" \
    --shell "/sbin/nologin" \
    --uid "${UID}" \
    appuser

RUN apt-get update && apt-get install -y \
    gcc \
    g++ \
    python3-dev \
  && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Copy dependency files first so the (slow) uv sync layer is cached and only
# rebuilds when pyproject.toml changes — not on every app-code edit.
COPY pyproject.toml ./
RUN mkdir -p src/poc_app
RUN uv sync --no-dev

# App code last — changing it does not bust the dependency layer above.
COPY . .
RUN uv sync --no-dev

RUN chown -R appuser:appuser /app
USER appuser

CMD ["uv", "run", "uvicorn", "poc_app.api:app", "--host", "0.0.0.0", "--port", "8080"]
