#!/usr/bin/env bash
# =============================================================================
# Sushi Platform - Safe Zero-Hassle VPS Deployment Script
# Triggered automatically by GitHub Actions over SSH (or manually on VPS).
# =============================================================================
set -Eeuo pipefail

APP_DIR="${APP_DIR:-/opt/sushi-platform}"
COMPOSE_FILE="infrastructure/docker/docker-compose.prod.yml"
SERVICES_TO_UPDATE=("$@")

cd "$APP_DIR"

if [[ ! -f ".env" ]]; then
  echo "ERROR: Missing ${APP_DIR}/.env! Copy .env.prod.example to .env first."
  exit 1
fi

# Load .env for TELEGRAM / GHCR variables if present
set -a
# shellcheck disable=SC1091
source .env
set +a

log() {
  printf '[%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*"
}

log "1/6 Syncing latest infrastructure & scripts from main branch..."
git fetch origin main
git reset --hard origin/main
chmod +x infrastructure/docker/init-db-prod/*.sh infrastructure/scripts/*.sh apps/api/docker-entrypoint.sh

log "2/6 Ensuring core infrastructure (Postgres, Redis, RabbitMQ) is up & healthy..."
docker compose --env-file .env -f "$COMPOSE_FILE" up -d postgres redis rabbitmq

# Wait until Postgres is healthy before running backup/migrations
for i in {1..30}; do
  if docker inspect --format='{{.State.Health.Status}}' sushi-postgres 2>/dev/null | grep -q "healthy"; then
    break
  fi
  sleep 2
done

# Pre-deploy safety backup (runs if .backup.env is configured and database already has tables)
if [[ -f "infrastructure/scripts/.backup.env" ]]; then
  log "3/6 Running pre-deploy database backup..."
  ./infrastructure/scripts/backup-gdrive.sh || log "WARN: Pre-deploy backup skipped/failed (continuing deploy)."
else
  log "3/6 Skipping pre-deploy backup (infrastructure/scripts/.backup.env not configured yet)."
fi

# Login to GHCR if token is provided by GitHub Actions
if [[ -n "${GHCR_TOKEN:-}" && -n "${GHCR_ACTOR:-}" ]]; then
  echo "$GHCR_TOKEN" | docker login ghcr.io -u "$GHCR_ACTOR" --password-stdin
fi

if [[ ${#SERVICES_TO_UPDATE[@]} -eq 0 ]]; then
  SERVICES_TO_UPDATE=(api storefront admin-web)
fi

log "4/6 Pulling updated images: ${SERVICES_TO_UPDATE[*]} ..."
docker compose --env-file .env -f "$COMPOSE_FILE" pull "${SERVICES_TO_UPDATE[@]}"

# Run Prisma migrations + seed-admin whenever API is included in deployment
if [[ " ${SERVICES_TO_UPDATE[*]} " == *" api "* ]]; then
  log "5/6 Running Prisma migrations & ensuring initial SUPER_ADMIN..."
  docker compose --env-file .env -f "$COMPOSE_FILE" run --rm --no-deps api migrate
else
  log "5/6 API unchanged — skipping database migration."
fi

log "6/6 Updating application containers & Nginx + Certbot reverse proxy..."
docker compose --env-file .env -f "$COMPOSE_FILE" stop caddy >/dev/null 2>&1 || true
docker compose --env-file .env -f "$COMPOSE_FILE" up -d "${SERVICES_TO_UPDATE[@]}"
docker compose --env-file .env -f "infrastructure/docker/docker-compose.nginx.yml" up -d

# Verify API Gateway healthcheck
log "Waiting for API Gateway health verification..."
HEALTH_OK="false"
for i in {1..24}; do
  if curl -fsS http://127.0.0.1:3000/health/redis >/dev/null 2>&1; then
    HEALTH_OK="true"
    break
  fi
  sleep 3
done

if [[ "$HEALTH_OK" != "true" ]]; then
  log "ERROR: API Gateway failed healthcheck after deploy! Check logs with: docker logs sushi-api"
  exit 1
fi

# Clean up dangling old images to save VPS disk space
docker image prune -f >/dev/null 2>&1 || true

log "✅ Deployment finished successfully!"
