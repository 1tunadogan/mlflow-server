# mlflow-server

Self-hosted **MLflow 3.19 + PostgreSQL 16** tracking server with Docker Compose.

## Features

- **PostgreSQL 16 (Alpine):** Persistent tracking store and Model Registry on a named volume (`mlflow_pgdata`).
- **HTTP Artifact Proxy (`--serve-artifacts`):** Clients upload and download artifacts over HTTP; files are stored in `./artifacts`.
- **Workspaces (`--enable-workspaces`):** Logical isolation for experiments and models across multiple projects.
- **Low-Memory Profile:** Background job execution disabled (`MLFLOW_SERVER_ENABLE_JOB_EXECUTION=false`), single worker, log rotation (`10m × 3`), and memory caps (`1 GiB` MLflow / `256 MiB` Postgres; ~390 MiB idle RAM).
- **macOS-Friendly Default Port:** Bound to `127.0.0.1:5001` to avoid AirPlay on port `5000`.

## Quick Start

```bash
git clone https://github.com/1tunadogan/mlflow-server.git
cd mlflow-server
./setup.sh
```

`./setup.sh` creates `.env` with a generated PostgreSQL password (`chmod 600`) if missing, prepares `./artifacts`, builds the image, and starts both services.

Open the UI at `http://localhost:5001` (or `http://mlflow.orb.local` on OrbStack).

## Connect a Project

Add to your project's `.env`:

```dotenv
MLFLOW_TRACKING_URI=http://localhost:5001
MLFLOW_WORKSPACE=<project-name>
MLFLOW_EXPERIMENT_NAME=<experiment-name>
```

## Configuration (`.env`)

| Variable | Default | Description |
|---|---|---|
| `MLFLOW_VERSION` | `3.19.0` | MLflow server image tag |
| `MLFLOW_PORT` | `5001` | Host port bound on `127.0.0.1` |
| `MLFLOW_WORKERS` | `1` | Uvicorn worker count |
| `POSTGRES_DB` | `mlflow` | PostgreSQL database name |
| `POSTGRES_USER` | `mlflow` | PostgreSQL user |
| `POSTGRES_PASSWORD` | *(generated)* | PostgreSQL password |

## Operations

```bash
# Stop / start (data is preserved)
docker compose stop
docker compose start

# Logs and resource usage
docker compose logs -f mlflow
docker stats --no-stream mlflow mlflow-postgres

# Database backup
source .env
docker exec mlflow-postgres pg_dump -U "$POSTGRES_USER" "$POSTGRES_DB" > mlflow_backup.sql

# Purge soft-deleted runs and artifacts for a workspace
source .env
docker exec \
  -e MLFLOW_ENABLE_WORKSPACES=true \
  -e MLFLOW_WORKSPACE=<workspace-name> \
  mlflow mlflow gc \
  --tracking-uri http://127.0.0.1:5000 \
  --backend-store-uri "postgresql+psycopg2://${POSTGRES_USER}:${POSTGRES_PASSWORD}@postgres:5432/${POSTGRES_DB}" \
  --artifacts-destination /mlflow/artifacts
```
