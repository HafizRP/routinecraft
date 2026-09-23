#!/bin/sh
set -e
PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$PROJECT_DIR"

if [ -f .env ]; then
  set -a
  . ./.env 2>/dev/null || true
  set +a
fi

DB_USER=${DB_USER:-routinecraft_app}
DB_NAME=${DB_NAME:-routinecraft_db}
DB_PORT=${DB_PORT:-5438}
mkdir -p "$PROJECT_DIR/backups"
BACKUP_FILE="$PROJECT_DIR/backups/routinecraft_backup_$(date +%Y%m%d_%H%M%S).sql.gz"

if [ -n "$DATABASE_URL" ]; then
  pg_dump "$DATABASE_URL" | gzip > "$BACKUP_FILE"
elif command -v docker >/dev/null 2>&1; then
  docker compose -p routinecraft exec -T postgres pg_dump -U "$DB_USER" "$DB_NAME" | gzip > "$BACKUP_FILE"
else
  pg_dump -U "$DB_USER" -h "${DB_HOST:-127.0.0.1}" -p "$DB_PORT" "$DB_NAME" | gzip > "$BACKUP_FILE"
fi

# retention 7 days
find "$PROJECT_DIR/backups" -name "routinecraft_backup_*.sql.gz" -mtime +7 -delete 2>/dev/null || true
echo "Backup created: $BACKUP_FILE"
ls -lh "$BACKUP_FILE"
