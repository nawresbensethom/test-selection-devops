#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
COMPOSE_FILE="$SCRIPT_DIR/docker-compose.yml"
ENV_FILE="$SCRIPT_DIR/.env"
BACKUP_DIR="${BACKUP_DIR:-$SCRIPT_DIR/backup}"
LOG_FILE="${LOG_FILE:-$SCRIPT_DIR/backup.log}"
TIMESTAMP="$(date +%Y%m%d_%H%M%S)"
WORK_DIR="$(mktemp -d)"
ARCHIVE_NAME="backup_${TIMESTAMP}.tar.gz"
FINAL_ARCHIVE="$BACKUP_DIR/$ARCHIVE_NAME"

log() {
  printf '[%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$1" | tee -a "$LOG_FILE"
}

cleanup() {
  rm -rf "$WORK_DIR"
}

trap cleanup EXIT

mkdir -p "$BACKUP_DIR"
touch "$LOG_FILE"

log "Starting Odoo backup"

if [ ! -f "$ENV_FILE" ]; then
  log "Missing environment file: $ENV_FILE"
  exit 1
fi

set -a
. "$ENV_FILE"
set +a

DB_DUMP="$WORK_DIR/odoo.sql"
FILESTORE_DIR="$WORK_DIR/filestore"
mkdir -p "$FILESTORE_DIR"

log "Dumping PostgreSQL database"
docker compose --env-file "$ENV_FILE" -f "$COMPOSE_FILE" exec -T db pg_dump -U "$POSTGRES_USER" "$POSTGRES_DB" > "$DB_DUMP"

log "Exporting Odoo filestore"
docker compose --env-file "$ENV_FILE" -f "$COMPOSE_FILE" exec -T odoo sh -c "tar -C /var/lib/odoo -cf - filestore" | tar -xf - -C "$FILESTORE_DIR"

log "Creating archive $FINAL_ARCHIVE"
tar -C "$WORK_DIR" -czf "$FINAL_ARCHIVE" odoo.sql filestore

log "Backup completed: $FINAL_ARCHIVE"
log "Cron example: 0 2 * * * /bin/bash $SCRIPT_DIR/backup.sh"
