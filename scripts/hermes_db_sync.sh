#!/usr/bin/env bash
set -e
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_DIR"
if [ -f .env ]; then set -a; source .env; set +a; fi
DB_USER=${DB_USER:-routinecraft_app}
DB_NAME=${DB_NAME:-routinecraft_db}
DB_PORT=${DB_PORT:-5438}
TRIGGER_TYPE=${TRIGGER_TYPE:-CRON}
START_MS=$(date +%s%3N)
DURATION_MS=0
finish_duration(){ DURATION_MS=$(( $(date +%s%3N) - START_MS )); }

# Read payload: file arg or stdin
PAYLOAD=""
if [ -n "$1" ] && [ -f "$1" ]; then
  PAYLOAD=$(cat "$1")
else
  if [ ! -t 0 ]; then PAYLOAD=$(cat); fi
fi
if [ -z "$PAYLOAD" ]; then
  echo "Quarantine Alert: No payload provided" >&2
  finish_duration
  docker compose -p routinecraft exec -T postgres psql -U "$DB_USER" -d "$DB_NAME" -c "INSERT INTO sync_logs (sync_date, status, trigger_type, categories_count, duration_ms, details, executed_at) VALUES (CURRENT_DATE,'FAILED','$TRIGGER_TYPE',0,$DURATION_MS,'No payload provided',NOW());" 2>/dev/null || true
  exit 1
fi

# Validate JSON syntax
if ! echo "$PAYLOAD" | jq empty 2>/dev/null; then
  echo "Quarantine Alert: Schema validation error: invalid JSON" >&2
  finish_duration
  docker compose -p routinecraft exec -T postgres psql -U "$DB_USER" -d "$DB_NAME" -c "INSERT INTO sync_logs (sync_date, status, trigger_type, categories_count, duration_ms, details, executed_at) VALUES (CURRENT_DATE,'FAILED','$TRIGGER_TYPE',0,$DURATION_MS,'Schema validation error: invalid JSON',NOW());" 2>/dev/null || true
  exit 1
fi
# Must be array of 5
LEN=$(echo "$PAYLOAD" | jq 'length' 2>/dev/null)
if [ "$LEN" != "5" ]; then
  echo "Quarantine Alert: Schema validation error: expected 5 chronotypes, got $LEN" >&2
  finish_duration
  docker compose -p routinecraft exec -T postgres psql -U "$DB_USER" -d "$DB_NAME" -c "INSERT INTO sync_logs (sync_date, status, trigger_type, categories_count, duration_ms, details, executed_at) VALUES (CURRENT_DATE,'FAILED','$TRIGGER_TYPE',0,$DURATION_MS,'Schema validation error: length !=5',NOW());" 2>/dev/null || true
  exit 1
fi
# Check required keys
for key in chronotype morning_protocol caffeine_window evening_winddown substitutions; do
  if ! echo "$PAYLOAD" | jq -e "all(.[]; has(\"$key\"))" > /dev/null; then
    echo "Quarantine Alert: Schema validation error: missing key $key" >&2
    finish_duration
    docker compose -p routinecraft exec -T postgres psql -U "$DB_USER" -d "$DB_NAME" -c "INSERT INTO sync_logs (sync_date, status, trigger_type, categories_count, duration_ms, details, executed_at) VALUES (CURRENT_DATE,'FAILED','$TRIGGER_TYPE',0,$DURATION_MS,'Schema validation error: missing $key',NOW());" 2>/dev/null || true
    exit 1
  fi
done

# Retry connect 3 times
for i in 1 2 3; do
  if docker compose -p routinecraft exec -T postgres pg_isready -U "$DB_USER" -d "$DB_NAME" > /dev/null 2>&1; then break; fi
  sleep 3
  if [ $i -eq 3 ]; then echo "DB connection failed after 3 attempts" >&2; exit 1; fi
done

# Upsert each chronotype - parameterized via stdin to avoid injection
SUCCESS=0
echo "$PAYLOAD" | jq -c '.[]' | while read -r item; do
  CHRONO=$(echo "$item" | jq -r '.chronotype')
  MP=$(echo "$item" | jq -c '.morning_protocol')
  CW=$(echo "$item" | jq -c '.caffeine_window')
  EW=$(echo "$item" | jq -c '.evening_winddown')
  SUBS=$(echo "$item" | jq -c '.substitutions')
  SRC=$(echo "$item" | jq -r '.source_summary // "Hermes AI Sync"')
  # Use psql with env vars, pass JSON as parameterized via --set
  docker compose -p routinecraft exec -T postgres psql -U "$DB_USER" -d "$DB_NAME" -v chrono="$CHRONO" -v mp="$MP" -v cw="$CW" -v ew="$EW" -v subs="$SUBS" -v src="$SRC" <<'PSQL'
INSERT INTO daily_circadian_plans (plan_date, chronotype, morning_protocol, caffeine_window, evening_winddown, substitutions, source_summary, updated_at)
VALUES (CURRENT_DATE, :'chrono', :'mp'::jsonb, :'cw'::jsonb, :'ew'::jsonb, :'subs'::jsonb, :'src', NOW())
ON CONFLICT (plan_date, chronotype) DO UPDATE SET morning_protocol=EXCLUDED.morning_protocol, caffeine_window=EXCLUDED.caffeine_window, evening_winddown=EXCLUDED.evening_winddown, substitutions=EXCLUDED.substitutions, source_summary=EXCLUDED.source_summary, updated_at=NOW();
PSQL
  if [ $? -eq 0 ]; then SUCCESS=$((SUCCESS+1)); fi
done

finish_duration
# Log success - use direct psql for sync_logs
docker compose -p routinecraft exec -T postgres psql -U "$DB_USER" -d "$DB_NAME" -c "INSERT INTO sync_logs (sync_date, status, trigger_type, categories_count, duration_ms, details, executed_at) VALUES (CURRENT_DATE,'SUCCESS','$TRIGGER_TYPE',5,$DURATION_MS,'Hermes sync success: 5 chronotypes',NOW());" > /dev/null

echo "Hermes sync completed: 5 chronotypes in ${DURATION_MS}ms"
exit 0
