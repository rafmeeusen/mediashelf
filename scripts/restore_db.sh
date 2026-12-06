#!/usr/bin/env bash
# Restore a custom-format pg_dump into the running db container, with
# objects owned by the app role. DESTRUCTIVE: wipes existing data first.
#
# Usage: scripts/restore_db.sh path/to/backup.dump

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DUMP="${1:?usage: restore_db.sh path/to/backup.dump}"

# shellcheck disable=SC1091
set -a; source "$REPO_DIR/.env"; set +a
DB_USER="${POSTGRES_USER:-mediashelf}"
DB_NAME="${POSTGRES_DB:-mediashelf}"

read -rp "This will DROP and recreate database $DB_NAME. Continue? [y/N] " answer
[[ "$answer" == "y" ]] || { echo "Aborted."; exit 1; }

docker compose -f "$REPO_DIR/docker-compose.yml" up -d db
docker compose -f "$REPO_DIR/docker-compose.yml" exec -T db \
  psql -U "$DB_USER" -d postgres <<SQL
DROP DATABASE IF EXISTS $DB_NAME;
CREATE DATABASE $DB_NAME OWNER $DB_USER;
SQL

base="$(basename "$DUMP")"
docker compose -f "$REPO_DIR/docker-compose.yml" cp "$DUMP" "db:/tmp/$base"
docker compose -f "$REPO_DIR/docker-compose.yml" exec db \
  pg_restore -U "$DB_USER" -d "$DB_NAME" --no-owner --no-privileges "/tmp/$base"
docker compose -f "$REPO_DIR/docker-compose.yml" exec db rm -f "/tmp/$base"
echo "Restore complete. Verify: docker compose exec db psql -U $DB_USER -d $DB_NAME -c '\\dt'"
