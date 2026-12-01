#!/usr/bin/env bash
# =============================================================================
# Sushi Platform - Safe PostgreSQL Restore Utility
# Restores from a local .dump / .dump.gpg file or pulls directly from Google Drive.
# =============================================================================
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENV_FILE="${BACKUP_ENV_FILE:-$SCRIPT_DIR/.backup.env}"

if [[ -f "$ENV_FILE" ]]; then
  # shellcheck disable=SC1090
  source "$ENV_FILE"
fi

PG_CONTAINER="${PG_CONTAINER:-sushi-postgres}"
POSTGRES_DB="${POSTGRES_DB:-sushi_platform}"
POSTGRES_USER="${POSTGRES_USER:-sushi_app}"
LOCAL_BACKUP_DIR="${LOCAL_BACKUP_DIR:-/opt/sushi-platform/backups}"
RCLONE_REMOTE="${RCLONE_REMOTE:-gdrive:SushiPlatform-Backups}"
BACKUP_ENCRYPTION_PASSPHRASE="${BACKUP_ENCRYPTION_PASSPHRASE:-}"

usage() {
  cat <<EOF
Cách dùng:
  $0 <duong-dan-file.dump[.gpg]>           Khôi phục từ file chỉ định trên VPS
  $0 --latest                              Khôi phục bản mới nhất (trên VPS hoặc tải từ Google Drive)
  $0 --from-gdrive <ten-file>              Tải file cụ thể từ ${RCLONE_REMOTE}/rolling/ và khôi phục
  $0 --list-gdrive                         Liệt kê các bản backup đang có trên Google Drive

Tuỳ chọn đi kèm:
  --schema <ten_schema>                    Chỉ khôi phục 1 schema (vd: ordering, catalog, identity, inventory)
  --force-disconnect                       Ngắt các kết nối API đang mở vào DB trước khi restore
  --yes                                    Bỏ qua bước hỏi xác nhận (dùng trong tự động hoá)
EOF
}

SOURCE_FILE=""
USE_LATEST="false"
GDRIVE_FILE=""
LIST_GDRIVE="false"
TARGET_SCHEMA=""
FORCE_DISCONNECT="false"
ASSUME_YES="false"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --latest)
      USE_LATEST="true"
      shift
      ;;
    --from-gdrive)
      GDRIVE_FILE="${2:-}"
      shift 2
      ;;
    --list-gdrive)
      LIST_GDRIVE="true"
      shift
      ;;
    --schema)
      TARGET_SCHEMA="${2:-}"
      shift 2
      ;;
    --force-disconnect)
      FORCE_DISCONNECT="true"
      shift
      ;;
    --yes)
      ASSUME_YES="true"
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      SOURCE_FILE="$1"
      shift
      ;;
  esac
done

if [[ "$LIST_GDRIVE" == "true" ]]; then
  echo "=== Bản backup gần đây (${RCLONE_REMOTE}/rolling/) ==="
  rclone lsl "${RCLONE_REMOTE}/rolling/" | sort -k2,3 | tail -n 30
  echo ""
  echo "=== Bản lưu hàng tháng (${RCLONE_REMOTE}/monthly/) ==="
  rclone lsl "${RCLONE_REMOTE}/monthly/" | sort -k2,3 || true
  exit 0
fi

TMP_WORK_DIR="$(mktemp -d /tmp/sushi-restore.XXXXXX)"
cleanup() {
  rm -rf "$TMP_WORK_DIR"
}
trap cleanup EXIT

# Resolve backup source file
if [[ -n "$GDRIVE_FILE" ]]; then
  echo "Đang tải ${GDRIVE_FILE} từ Google Drive..."
  if rclone lsf "${RCLONE_REMOTE}/rolling/" --include "$GDRIVE_FILE" | grep -q .; then
    rclone copy "${RCLONE_REMOTE}/rolling/${GDRIVE_FILE}" "$TMP_WORK_DIR/"
  else
    rclone copy "${RCLONE_REMOTE}/monthly/${GDRIVE_FILE}" "$TMP_WORK_DIR/"
  fi
  SOURCE_FILE="${TMP_WORK_DIR}/${GDRIVE_FILE}"
elif [[ "$USE_LATEST" == "true" ]]; then
  LATEST_LOCAL="$(find "$LOCAL_BACKUP_DIR/rolling" -maxdepth 1 -type f \( -name "*.dump" -o -name "*.dump.gpg" \) 2>/dev/null | sort | tail -n 1 || true)"
  if [[ -n "$LATEST_LOCAL" ]]; then
    SOURCE_FILE="$LATEST_LOCAL"
  else
    echo "Không tìm thấy bản cục bộ, đang tìm bản mới nhất trên Google Drive..."
    LATEST_REMOTE="$(rclone lsf "${RCLONE_REMOTE}/rolling/" --files-only | sort | tail -n 1)"
    if [[ -z "$LATEST_REMOTE" ]]; then
      echo "LỖI: Không tìm thấy bản backup nào trên VPS lẫn Google Drive."
      exit 1
    fi
    rclone copy "${RCLONE_REMOTE}/rolling/${LATEST_REMOTE}" "$TMP_WORK_DIR/"
    SOURCE_FILE="${TMP_WORK_DIR}/${LATEST_REMOTE}"
  fi
fi

if [[ -z "$SOURCE_FILE" || ! -f "$SOURCE_FILE" ]]; then
  echo "LỖI: Không tìm thấy file backup: ${SOURCE_FILE:-<chưa chọn>}"
  usage
  exit 1
fi

echo "------------------------------------------------------------"
echo "File khôi phục : $SOURCE_FILE"
echo "Container đích : $PG_CONTAINER (DB: $POSTGRES_DB)"
echo "Schema đích    : ${TARGET_SCHEMA:-TẤT CẢ SCHEMAS}"
echo "------------------------------------------------------------"

if [[ "$ASSUME_YES" != "true" ]]; then
  read -r -p "CẢNH BÁO: Dữ liệu hiện tại sẽ bị ghi đè. Nhập 'RESTORE' để tiếp tục: " CONFIRM
  if [[ "$CONFIRM" != "RESTORE" ]]; then
    echo "Đã huỷ thao tác khôi phục."
    exit 0
  fi
fi

# Decrypt if file ends with .gpg
DUMP_TO_RESTORE="$SOURCE_FILE"
if [[ "$SOURCE_FILE" == *.gpg ]]; then
  echo "Đang giải mã file .gpg..."
  DUMP_TO_RESTORE="${TMP_WORK_DIR}/decrypted.dump"
  if [[ -n "$BACKUP_ENCRYPTION_PASSPHRASE" ]]; then
    printf '%s' "$BACKUP_ENCRYPTION_PASSPHRASE" | gpg \
      --batch --yes --quiet \
      --pinentry-mode loopback \
      --passphrase-fd 0 \
      --decrypt -o "$DUMP_TO_RESTORE" "$SOURCE_FILE"
  else
    gpg --decrypt -o "$DUMP_TO_RESTORE" "$SOURCE_FILE"
  fi
fi

# Verify archive before touching the live database
echo "Đang kiểm tra tính toàn vẹn của file dump..."
docker exec -i "$PG_CONTAINER" pg_restore --list < "$DUMP_TO_RESTORE" >/dev/null

# Take an emergency pre-restore snapshot locally
mkdir -p "$LOCAL_BACKUP_DIR/pre-restore"
SAFETY_SNAP="${LOCAL_BACKUP_DIR}/pre-restore/pre_restore_$(date '+%Y%m%d_%H%M%S').dump"
echo "Đang tạo bản chụp an toàn trước khi ghi đè tại: $SAFETY_SNAP ..."
docker exec "$PG_CONTAINER" pg_dump -U "$POSTGRES_USER" -d "$POSTGRES_DB" -Fc --no-owner --no-acl > "$SAFETY_SNAP" || true

if [[ "$FORCE_DISCONNECT" == "true" ]]; then
  echo "Đang ngắt các kết nối hiện tại tới ${POSTGRES_DB}..."
  docker exec "$PG_CONTAINER" psql -U "$POSTGRES_USER" -d postgres -c \
    "SELECT pg_terminate_backend(pid) FROM pg_stat_activity WHERE datname = '${POSTGRES_DB}' AND pid <> pg_backend_pid();" >/dev/null
fi

# Ensure schemas exist before restore
docker exec "$PG_CONTAINER" psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -c "
  CREATE EXTENSION IF NOT EXISTS \"pgcrypto\";
  CREATE SCHEMA IF NOT EXISTS identity;
  CREATE SCHEMA IF NOT EXISTS catalog;
  CREATE SCHEMA IF NOT EXISTS ordering;
  CREATE SCHEMA IF NOT EXISTS inventory;
  CREATE SCHEMA IF NOT EXISTS purchasing;
  CREATE SCHEMA IF NOT EXISTS finance;
" >/dev/null

RESTORE_ARGS=(-U "$POSTGRES_USER" -d "$POSTGRES_DB" --clean --if-exists --no-owner --no-acl)
if [[ -n "$TARGET_SCHEMA" ]]; then
  RESTORE_ARGS+=(-n "$TARGET_SCHEMA")
fi

echo "Đang tiến hành pg_restore..."
docker exec -i "$PG_CONTAINER" pg_restore "${RESTORE_ARGS[@]}" < "$DUMP_TO_RESTORE"

# Re-apply grants so service-specific roles (identity_app, ordering_app, etc.) retain full access
echo "Đang cấp lại quyền truy cập các schema cho các service role..."
docker exec -i "$PG_CONTAINER" psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB" <<'EOSQL' >/dev/null
DO $$
DECLARE
  r RECORD;
BEGIN
  FOR r IN (
    SELECT * FROM (VALUES
      ('identity',   'identity_app'),
      ('catalog',    'catalog_app'),
      ('ordering',   'ordering_app'),
      ('inventory',  'inventory_app'),
      ('purchasing', 'purchasing_app'),
      ('finance',    'finance_app')
    ) AS t(schema_name, role_name)
  ) LOOP
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = r.role_name) THEN
      EXECUTE format('GRANT USAGE, CREATE ON SCHEMA %I TO %I', r.schema_name, r.role_name);
      EXECUTE format('GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA %I TO %I', r.schema_name, r.role_name);
      EXECUTE format('GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA %I TO %I', r.schema_name, r.role_name);
      EXECUTE format('ALTER DEFAULT PRIVILEGES IN SCHEMA %I GRANT ALL ON TABLES TO %I', r.schema_name, r.role_name);
      EXECUTE format('ALTER DEFAULT PRIVILEGES IN SCHEMA %I GRANT ALL ON SEQUENCES TO %I', r.schema_name, r.role_name);
    END IF;
  END LOOP;
END $$;
EOSQL

echo "✅ Khôi phục dữ liệu hoàn tất! Bản chụp trước khi restore được giữ tại: $SAFETY_SNAP"
