#!/usr/bin/env bash
set -e
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_DIR"
if [ -f .env ]; then set -a; source .env; set +a; fi
DB_USER=${DB_USER:-routinecraft_app}
DB_NAME=${DB_NAME:-routinecraft_db}
mkdir -p "$PROJECT_DIR/backups"
BACKUP_FILE="$PROJECT_DIR/backups/routinecraft_backup_$(date +%Y%m%d_%H%M%S).sql.gz"
docker compose -p routinecraft exec -T postgres pg_dump -U "$DB_USER" "$DB_NAME" | gzip > "$BACKUP_FILE"
# retention 7 days
find "$PROJECT_DIR/backups" -name "routinecraft_backup_*.sql.gz" -mtime +7 -delete 2>/dev/null || true
echo "Backup created: $BACKUP_FILE"
ls -lh "$BACKUP_FILE"
