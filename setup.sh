#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

if ! command -v docker >/dev/null 2>&1; then
  echo "Error: docker not found (OrbStack or Docker Desktop must be installed and running)." >&2
  exit 1
fi

mkdir -p artifacts

if [ ! -f .env ]; then
  if command -v openssl >/dev/null 2>&1; then
    PW="$(openssl rand -hex 16)"
  else
    PW="$(python3 -c 'import secrets; print(secrets.token_hex(16))')"
  fi

  cat > .env <<EOF
MLFLOW_VERSION=3.19.0
MLFLOW_PORT=5001
MLFLOW_WORKERS=1
POSTGRES_DB=mlflow
POSTGRES_USER=mlflow
POSTGRES_PASSWORD=${PW}
EOF
  chmod 600 .env
  echo "Created .env with a generated Postgres password (chmod 600)."
else
  echo "Keeping existing .env."
fi

# shellcheck disable=SC1091
source .env

docker compose up -d --build --wait

echo ""
echo "MLflow server is ready!"
echo "  Local URL    : http://localhost:${MLFLOW_PORT}"
echo "  OrbStack URL : http://mlflow.orb.local"
