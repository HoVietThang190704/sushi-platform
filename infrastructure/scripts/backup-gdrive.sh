#!/usr/bin/env bash
# =============================================================================
# Sushi Platform - Automated PostgreSQL Backup to Local Disk & Google Drive
# Supports both VPS Docker PostgreSQL and external PostgreSQL (e.g., Neon).
# =============================================================================
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENV_FILE="${BACKUP_ENV_FILE:-$SCRIPT_DIR/.backup.env}"

if [[ -f "$ENV_FILE" ]]; then
  # shellcheck disable=SC1090
  source "$ENV_FILE"
fi

# Defaults
BACKUP_SOURCE_MODE="${BACKUP_SOURCE_MODE:-docker}"
PG_CONTAINER="${PG_CONTAINER:-sushi-postgres}"
POSTGRES_DB="${POSTGRES_DB:-sushi_platform}"
POSTGRES_USER="${POSTGRES_USER:-sushi_app}"
EXTERNAL_DATABASE_URL="${EXTERNAL_DATABASE_URL:-}"

LOCAL_BACKUP_DIR="${LOCAL_BACKUP_DIR:-/opt/sushi-platform/backups}"
LOCAL_RETENTION_DAYS="${LOCAL_RETENTION_DAYS:-5}"

ENABLE_GDRIVE_UPLOAD="${ENABLE_GDRIVE_UPLOAD:-true}"
RCLONE_REMOTE="${RCLONE_REMOTE:-gdrive:SushiPlatform-Backups}"
REMOTE_ROLLING_RETENTION_DAYS="${REMOTE_ROLLING_RETENTION_DAYS:-60}"
REMOTE_MONTHLY_RETENTION_DAYS="${REMOTE_MONTHLY_RETENTION_DAYS:-730}"
GDRIVE_SKIP_TRASH="${GDRIVE_SKIP_TRASH:-true}"

BACKUP_ENCRYPTION_PASSPHRASE="${BACKUP_ENCRYPTION_PASSPHRASE:-}"
TELEGRAM_BOT_TOKEN="${TELEGRAM_BOT_TOKEN:-}"
TELEGRAM_CHAT_ID="${TELEGRAM_CHAT_ID:-}"
TELEGRAM_NOTIFY_DAILY_OK="${TELEGRAM_NOTIFY_DAILY_OK:-false}"

HOSTNAME_STR="$(hostname)"
TIMESTAMP="$(date '+%Y%m%d_%H%M%S')"
CURRENT_MONTH="$(date '+%Y-%m')"
CURRENT_DAY="$(date '+%d')"
CURRENT_HOUR="$(date '+%H')"
LOCK_FILE="/tmp/sushi-db-backup.lock"
TMP_DUMP=""

log() {
  printf '[%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*"
}

send_telegram() {
  local message="$1"
  if [[ -n "$TELEGRAM_BOT_TOKEN" && -n "$TELEGRAM_CHAT_ID" ]]; then
    curl -fsS --max-time 10 -X POST \
      "https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/sendMessage" \
      --data-urlencode "chat_id=${TELEGRAM_CHAT_ID}" \
      --data-urlencode "text=${message}" \
      --data-urlencode "parse_mode=HTML" >/dev/null 2>&1 || true
  fi
}

cleanup_on_error() {
  local exit_code=$?
  local line_no=$1
  if [[ -n "$TMP_DUMP" && -f "$TMP_DUMP" ]]; then
    rm -f "$TMP_DUMP"
  fi
  log "ERROR: Backup failed at line ${line_no} (exit code ${exit_code})."
  send_telegram "❌ <b>[Sushi Backup FAILED]</b>%0AHost: <code>${HOSTNAME_STR}</code>%0ATime: $(date '+%Y-%m-%d %H:%M:%S')%0ALine: ${line_no} (code ${exit_code})"
  exit "$exit_code"
}
trap 'cleanup_on_error $LINENO' ERR

# Prevent overlapping runs if a previous upload is still in progress
exec 9>"$LOCK_FILE"
if ! flock -n 9; then
  log "WARN: Another backup process is already running. Skipping this run."
  exit 0
fi

mkdir -p "$LOCAL_BACKUP_DIR/rolling"
chmod 700 "$LOCAL_BACKUP_DIR"

RAW_FILENAME="${POSTGRES_DB}_${TIMESTAMP}.dump"
TMP_DUMP="${LOCAL_BACKUP_DIR}/rolling/.tmp_${RAW_FILENAME}"

log "Starting PostgreSQL backup (mode=${BACKUP_SOURCE_MODE})..."

# 1. Create custom-format compressed dump (-Fc)
if [[ "$BACKUP_SOURCE_MODE" == "docker" ]]; then
  docker exec "$PG_CONTAINER" pg_dump \
    -U "$POSTGRES_USER" \
    -d "$POSTGRES_DB" \
    -Fc \
    --no-owner \
    --no-acl > "$TMP_DUMP"

  # Verify archive integrity before accepting it
  TOC_COUNT="$(docker exec -i "$PG_CONTAINER" pg_restore --list < "$TMP_DUMP" | grep -Ev '^(;|$)' | wc -l)"
elif [[ "$BACKUP_SOURCE_MODE" == "external_url" ]]; then
  if [[ -z "$EXTERNAL_DATABASE_URL" ]]; then
    log "ERROR: EXTERNAL_DATABASE_URL is empty while BACKUP_SOURCE_MODE=external_url"
    false
  fi
  pg_dump "$EXTERNAL_DATABASE_URL" \
    -Fc \
    --no-owner \
    --no-acl \
    -f "$TMP_DUMP"

  TOC_COUNT="$(pg_restore --list "$TMP_DUMP" | grep -Ev '^(;|$)' | wc -l)"
else
  log "ERROR: Unknown BACKUP_SOURCE_MODE=${BACKUP_SOURCE_MODE}"
  false
fi

if [[ ! -s "$TMP_DUMP" || "$TOC_COUNT" -lt 1 ]]; then
  log "ERROR: Dump verification failed (empty file or 0 objects in TOC)."
  false
fi
log "Dump verified successfully (${TOC_COUNT} archive entries)."

# 2. Optional AES-256 GPG encryption before storing/uploading
if [[ -n "$BACKUP_ENCRYPTION_PASSPHRASE" ]]; then
  FINAL_FILENAME="${RAW_FILENAME}.gpg"
  FINAL_PATH="${LOCAL_BACKUP_DIR}/rolling/${FINAL_FILENAME}"
  printf '%s' "$BACKUP_ENCRYPTION_PASSPHRASE" | gpg \
    --batch --yes --quiet \
    --pinentry-mode loopback \
    --passphrase-fd 0 \
    --symmetric --cipher-algo AES256 \
    -o "$FINAL_PATH" "$TMP_DUMP"
  rm -f "$TMP_DUMP"
else
  FINAL_FILENAME="${RAW_FILENAME}"
  FINAL_PATH="${LOCAL_BACKUP_DIR}/rolling/${FINAL_FILENAME}"
  mv "$TMP_DUMP" "$FINAL_PATH"
fi

chmod 600 "$FINAL_PATH"
TMP_DUMP=""
FILE_SIZE_HUMAN="$(du -h "$FINAL_PATH" | cut -f1)"
log "Saved local backup: ${FINAL_PATH} (${FILE_SIZE_HUMAN})"

# 3. Upload to Google Drive via rclone
if [[ "$ENABLE_GDRIVE_UPLOAD" == "true" ]]; then
  if ! command -v rclone >/dev/null 2>&1; then
    log "ERROR: rclone is not installed, cannot upload to Google Drive."
    false
  fi

  RCLONE_FLAGS=(--transfers 2 --retries 3 --low-level-retries 10)
  if [[ "$GDRIVE_SKIP_TRASH" == "true" ]]; then
    RCLONE_FLAGS+=(--drive-use-trash=false)
  fi

  log "Uploading ${FINAL_FILENAME} to ${RCLONE_REMOTE}/rolling/ ..."
  rclone copy "$FINAL_PATH" "${RCLONE_REMOTE}/rolling/" "${RCLONE_FLAGS[@]}"

  # On the 1st of the month (or if this month's snapshot is missing), keep a monthly copy
  EXT="${FINAL_FILENAME#"$RAW_FILENAME"}"
  MONTHLY_NAME="${POSTGRES_DB}_${CURRENT_MONTH}.dump${EXT}"
  if [[ "$CURRENT_DAY" == "01" ]]; then
    EXISTING_MONTHLY="$(rclone lsf "${RCLONE_REMOTE}/monthly/" --include "${MONTHLY_NAME}" 2>/dev/null || true)"
    if [[ -z "$EXISTING_MONTHLY" ]]; then
      log "Saving monthly archive: ${RCLONE_REMOTE}/monthly/${MONTHLY_NAME} ..."
      rclone copyto "$FINAL_PATH" "${RCLONE_REMOTE}/monthly/${MONTHLY_NAME}" "${RCLONE_FLAGS[@]}"
    fi
  fi

  # Prune expired remote backups
  log "Pruning Google Drive rolling backups older than ${REMOTE_ROLLING_RETENTION_DAYS} days..."
  rclone delete "${RCLONE_REMOTE}/rolling/" --min-age "${REMOTE_ROLLING_RETENTION_DAYS}d" "${RCLONE_FLAGS[@]}" || true

  log "Pruning Google Drive monthly backups older than ${REMOTE_MONTHLY_RETENTION_DAYS} days..."
  rclone delete "${RCLONE_REMOTE}/monthly/" --min-age "${REMOTE_MONTHLY_RETENTION_DAYS}d" "${RCLONE_FLAGS[@]}" || true
fi

# 4. Prune expired local backups on VPS
log "Pruning local backups older than ${LOCAL_RETENTION_DAYS} days..."
find "$LOCAL_BACKUP_DIR/rolling" -maxdepth 1 -type f \( -name "*.dump" -o -name "*.dump.gpg" \) -mtime +"$LOCAL_RETENTION_DAYS" -delete

log "Backup completed successfully: ${FINAL_FILENAME} (${FILE_SIZE_HUMAN})"

# Optional daily heartbeat notification (between 00:00 and 02:59)
if [[ "$TELEGRAM_NOTIFY_DAILY_OK" == "true" && "$((10#$CURRENT_HOUR))" -lt 3 ]]; then
  send_telegram "✅ <b>[Sushi Daily Backup OK]</b>%0AHost: <code>${HOSTNAME_STR}</code>%0AFile: <code>${FINAL_FILENAME}</code> (${FILE_SIZE_HUMAN})%0ARemote: <code>${RCLONE_REMOTE}</code>"
fi
