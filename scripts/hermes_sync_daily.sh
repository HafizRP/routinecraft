#!/usr/bin/env bash
set -e
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export TRIGGER_TYPE=MANUAL_ADMIN
exec "$PROJECT_DIR/scripts/hermes_db_sync.sh" "$@"
