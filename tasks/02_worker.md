# TASK SPECIFICATION: 02_worker (ai-agent)
# ROLE: Hermes Agent Native Cron & Direct DB Sync Engineer
# TARGET BRANCH: feat/hermes-cron-db-sync
# DEPENDENCIES: [01_backend]
# MODEL TIER: flagship-reasoning

## 1. OBJECTIVE
Implement the native cron scheduler integration, direct PostgreSQL ingestion script with JSON schema quarantine guard, database backup utility, and production sample payload for RoutineCraft.

---

## 2. DIRECT DATABASE SYNC SCRIPT (`scripts/hermes_db_sync.sh`)

### 2.1 Technical & Operational Requirements
- **Dual Ingestion Mode**:
  1. File argument: `./scripts/hermes_db_sync.sh scripts/sample_hermes_payload.json`
  2. STDIN stream: `cat payload.json | ./scripts/hermes_db_sync.sh`
- **Telemetry & Duration Tracking**:
  - Capture start time: `START_MS=$(date +%s%3N)`
  - Calculate elapsed time upon exit: `DURATION_MS=$(( $(date +%s%3N) - START_MS ))`
  - Ingest `duration_ms` into `sync_logs` table.
- **Connection Resilience**:
  - 3-attempt connection retry loop (3-second delays between attempts) to handle container boot race conditions.
  - Automatically read connection details from `.env` (`DB_USER`, `DB_PASSWORD`, `DB_NAME`, `DB_HOST`, `DB_PORT`).
  - Support both local `psql` and Docker execution: `docker compose -p routinecraft exec -T postgres psql -U "$DB_USER" -d "$DB_NAME"`.

### 2.2 JSON Schema Quarantine Guard Specification
Before executing any SQL mutation, validate incoming data using `jq`:
1. **Valid JSON Syntax**:
   ```bash
   echo "$PAYLOAD" | jq empty > /dev/null 2>&1
   ```
2. **Array Length & Type Validation**:
   - Must be a JSON array containing exactly 5 elements (one per chronotype category):
   ```bash
   COUNT=$(echo "$PAYLOAD" | jq 'if type=="array" then length else 0 end')
   if [ "$COUNT" -ne 5 ]; then ...
   ```
3. **Mandatory Keys Validation across all 5 items**:
   - Each object must contain:
     - `chronotype`: Valid enum (`EARLY_LARK`, `STANDARD_DIURNAL`, `LATE_OWL`, `SHIFT_WORKER`, `BURNOUT_RECOVERY`)
     - `plan_date`: ISO 8601 Date (`YYYY-MM-DD`)
     - `morning_protocol`: Object containing `wake_time`, `solar_lux_target`, `sunlight_exposure_min_minutes`, `instructions`
     - `caffeine_window`: Object containing `earliest_sip_time`, `cutoff_time`, `first_cup_delay_minutes`, `max_daily_mg`
     - `evening_winddown`: Object containing `curfew_start_time`, `screen_dimming_lux`, `recommended_practices`
     - `substitutions`: Object containing `rainy_day`, `overcast_sky`, `indoor_worker`, `late_workout`, `shift_adaptation`
4. **Quarantine Handling**:
   - If ANY validation fails:
     - Record failure in `sync_logs`: `INSERT INTO sync_logs (sync_date, status, trigger_type, duration_ms, details) VALUES (CURRENT_DATE, 'FAILED', '${TRIGGER_TYPE:-CRON}', $DURATION_MS, 'Schema quarantine rejection: validation failed');`
     - Do NOT touch existing `daily_circadian_plans` rows (strict data preservation).
     - Print clear error diagnostics to STDERR.
     - Exit immediately with return code `1`.

### 2.3 Atomic Parameterized SQL Upsert
On successful schema validation, iterate over the 5 items and execute atomic SQL upserts within a single transaction:
```sql
INSERT INTO daily_circadian_plans (
    plan_date,
    chronotype,
    morning_protocol,
    caffeine_window,
    evening_winddown,
    substitutions,
    source_summary,
    updated_at
) VALUES (
    '$PLAN_DATE',
    '$CHRONOTYPE',
    '$MORNING_PROTOCOL'::jsonb,
    '$CAFFEINE_WINDOW'::jsonb,
    '$EVENING_WINDDOWN'::jsonb,
    '$SUBSTITUTIONS'::jsonb,
    '$SOURCE_SUMMARY',
    NOW()
)
ON CONFLICT (plan_date, chronotype)
DO UPDATE SET
    morning_protocol = EXCLUDED.morning_protocol,
    caffeine_window = EXCLUDED.caffeine_window,
    evening_winddown = EXCLUDED.evening_winddown,
    substitutions = EXCLUDED.substitutions,
    source_summary = EXCLUDED.source_summary,
    updated_at = NOW();
```
Upon completion, write success audit:
```sql
INSERT INTO sync_logs (sync_date, status, trigger_type, categories_updated, duration_ms, details)
VALUES (CURRENT_DATE, 'SUCCESS', '${TRIGGER_TYPE:-CRON}', 5, $DURATION_MS, 'Successfully ingested 5 chronotype plans');
```

---

## 3. HERMES AGENT CRON SETUP SCRIPT (`scripts/hermes_cron_setup.sh`)
- Dynamically detect project root:
  ```bash
  PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
  ```
- Register recurring daily cron at 04:30 AM UTC:
  ```bash
  hermes cron add "30 4 * * *"     "[RoutineCraft Circadian Worker] Research reputable chronobiology and solar light literature (Stanford Sleep Center, Salk Institute, Huberman Lab) and synthesize daily morning solar, caffeine timing, and evening wind-down protocols for all 5 chronotypes adhering to the RoutineCraft schema. Pipe the 5-category JSON array directly into the sync script: cd $PROJECT_DIR && cat << 'EOF' | ./scripts/hermes_db_sync.sh. Confirm exit code 0 and output structured daily circadian digest with sync status."     --deliver "${HERMES_DELIVERY_TARGET:-telegram:-1003823512531:39}"
  ```
- Print confirmation with registered cron schedule and delivery target.

---

## 4. MANUAL ON-DEMAND SYNC SCRIPT (`scripts/hermes_sync_daily.sh`)
- Allows developers and admin portal to trigger instant AI sync:
  ```bash
  #!/bin/bash
  export TRIGGER_TYPE="MANUAL_ADMIN"
  PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
  "$PROJECT_DIR/scripts/hermes_db_sync.sh" "${1:-$PROJECT_DIR/scripts/sample_hermes_payload.json}"
  ```

---

## 5. AUTOMATED DATABASE BACKUP SCRIPT (`scripts/db_backup.sh`)
- Ensures `$PROJECT_DIR/backups` directory exists.
- Executes PostgreSQL dump with gzip compression:
  ```bash
  BACKUP_FILE="$PROJECT_DIR/backups/routinecraft_backup_$(date +%Y%m%d_%H%M%S).sql.gz"
  docker compose -p routinecraft exec -T postgres pg_dump -U "$DB_USER" "$DB_NAME" | gzip > "$BACKUP_FILE"
  ```
- Enforces 7-day retention policy:
  ```bash
  find "$PROJECT_DIR/backups" -name "routinecraft_backup_*.sql.gz" -mtime +7 -delete
  ```
- Ensures `backups/` is ignored by `.gitignore` and `.hermesignore`.

---

## 6. SAMPLE HERMES PAYLOAD (`scripts/sample_hermes_payload.json`)
Must contain complete production-valid JSON data for all 5 chronotypes:
- `EARLY_LARK`
- `STANDARD_DIURNAL`
- `LATE_OWL`
- `SHIFT_WORKER`
- `BURNOUT_RECOVERY`

Each with realistic protocol parameters, solar targets, caffeine cutoff formulas, and weather substitutions.

---

## 7. VERIFICATION CRITERIA FOR TASK 2
1. Passing malformed JSON (broken syntax or missing keys) to `./scripts/hermes_db_sync.sh` triggers schema quarantine, prints error, inserts `FAILED` row into `sync_logs`, and exits code 1.
2. Passing valid `./scripts/sample_hermes_payload.json` executes cleanly, inserts/upserts all 5 chronotypes, inserts `SUCCESS` into `sync_logs` with `duration_ms >= 0`, and exits code 0.
3. Executing `./scripts/db_backup.sh` generates a valid non-empty `.sql.gz` backup file and cleans up archives older than 7 days.
4. Executing `./scripts/hermes_cron_setup.sh` displays proper syntax and path resolution.

---

## 8. OWNED FILES & BOUNDARIES
- **Owned**: `scripts/hermes_db_sync.sh`, `scripts/hermes_cron_setup.sh`, `scripts/hermes_sync_daily.sh`, `scripts/db_backup.sh`, `scripts/sample_hermes_payload.json`
- **Forbidden**: `internal/*`, `migrations/*`, `main.go`, `Dockerfile`, `docker-compose.yml`

## 9. EXIT PROTOCOL
Output valid JSON adhering to `contracts/task_output.schema.json`.
