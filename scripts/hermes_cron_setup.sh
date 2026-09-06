#!/usr/bin/env bash
set -e
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [ -f "$PROJECT_DIR/.env" ]; then set -a; source "$PROJECT_DIR/.env"; set +a; fi
HERMES_TARGET=${HERMES_DELIVERY_TARGET:-telegram:-1003823512531:39}
echo "Setting up Hermes cron for RoutineCraft at $PROJECT_DIR -> $HERMES_TARGET"
hermes cron create "30 4 * * *" "You are the RoutineCraft Circadian & Sleep Researcher. 1. Research reputable chronobiology and solar light literature (Stanford Sleep Center, Salk Institute, Huberman Lab) and synthesize daily morning solar, caffeine timing, and evening wind-down protocols for all 5 chronotype categories adhering to the RoutineCraft schema. 2. Pipe the 5-category JSON array directly into the sync script: cd $PROJECT_DIR && cat << 'EOF' | ./scripts/hermes_db_sync.sh. 3. Confirm exit code 0 and output a structured daily circadian digest with sync status." --deliver "$HERMES_TARGET" || echo "hermes cron create failed (may already exist)"
