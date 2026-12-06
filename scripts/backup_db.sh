#!/usr/bin/env bash
# Back up the MediaShelf Postgres database from the db-data volume via
# `docker compose exec` — no external Postgres server, no client tools needed.
#
# Usage: scripts/backup_db.sh
# Reads POSTGRES_USER/POSTGRES_DB from .env in the repo root.

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BACKUP_DIR="${MEDIASHELF_BACKUP_DIR:-$HOME/backups/mediashelf}"
RETENTION_DAYS="${MEDIASHELF_BACKUP_RETENTION_DAYS:-30}"

# shellcheck disable=SC1091
set -a; source "$REPO_DIR/.env"; set +a
DB_USER="${POSTGRES_USER:-mediashelf}"
DB_NAME="${POSTGRES_DB:-mediashelf}"

mkdir -p "$BACKUP_DIR"
timestamp="$(date +%Y%m%d_%H%M%S)"
dump_file="$BACKUP_DIR/${DB_NAME}_${timestamp}.dump"

echo "Backing up $DB_NAME to $dump_file ..."
docker compose -f "$REPO_DIR/docker-compose.yml" exec -T db \
  pg_dump -U "$DB_USER" -Fc "$DB_NAME" > "$dump_file"

echo "Backup written: $dump_file ($(du -h "$dump_file" | cut -f1))"
find "$BACKUP_DIR" -name "${DB_NAME}_*.dump" -mtime +"$RETENTION_DAYS" -print -delete
echo "Done. $(find "$BACKUP_DIR" -name "${DB_NAME}_*.dump" | wc -l) backup(s) retained in $BACKUP_DIR."
