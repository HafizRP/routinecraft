# TASK SPECIFICATION: 06_verify (release-agent)
# ROLE: Release Engineer & QA Automation Lead
# TARGET BRANCH: main
# DEPENDENCIES: [05_infra]
# MODEL TIER: fast-eval

## 1. OBJECTIVE
Generate secure production environment configurations, launch Docker containers, execute the exhaustive 25-step smoke test suite, and author final operational documentation.

---

## 2. SECURE ENVIRONMENT CONFIGURATOR (`scripts/setup_env.sh`)

### 2.1 Technical & Security Flow
1. **Sanitized Baseline**:
   - Check if `.env` exists. If absent, copy from `.env.example`.
2. **Pre-flight Port Conflict Check & Auto-Increment**:
   - Check PostgreSQL target port (default `5438`):
     ```bash
     DB_PORT=5438
     while nc -z 127.0.0.1 $DB_PORT 2>/dev/null || lsof -i :$DB_PORT >/dev/null 2>&1; do
       echo "[Port Conflict] Port $DB_PORT is in use. Incrementing..."
       DB_PORT=$((DB_PORT + 1))
     done
     ```
   - Check Web App target port (default `8085`):
     ```bash
     APP_PORT=8085
     while nc -z 127.0.0.1 $APP_PORT 2>/dev/null || lsof -i :$APP_PORT >/dev/null 2>&1; do
       echo "[Port Conflict] Port $APP_PORT is in use. Incrementing..."
       APP_PORT=$((APP_PORT + 1))
     done
     ```
3. **Cryptographic Secret Generation**:
   - Generate secure random secrets (`openssl rand -hex`):
     - `DB_PASSWORD=$(openssl rand -hex 24)`
     - `JWT_SECRET=$(openssl rand -hex 32)`
     - `SESSION_SECRET=$(openssl rand -hex 32)`
4. **Environment File Population**:
   - Write resolved `DB_PORT`, `APP_PORT`, and generated secrets into `.env`.
   - Ensure `.env` file permissions are restricted: `chmod 600 .env`.

---

## 3. CONTAINER LAUNCH & HEALTH POLLING
1. Build and start containers in detached mode:
   ```bash
   docker compose -p routinecraft up -d --build
   ```
2. Poll liveness endpoint until healthy:
   ```bash
   echo "Waiting for RoutineCraft app to report healthy on port $APP_PORT..."
   for i in $(seq 1 30); do
     STATUS=$(curl -s -o /dev/null -w "%{http_code}" "http://127.0.0.1:${APP_PORT}/healthz" || true)
     if [ "$STATUS" = "200" ]; then
       echo "RoutineCraft app healthy on attempt $i!"
       break
     fi
     sleep 2
   done
   ```

---

## 4. THE 25-STEP AUTOMATED VERIFICATION SUITE (`verify.sh`)

Every step must execute non-interactively, assert expected outcomes, and fail fast if an error occurs:

1. **Step 1: Client Registration & Session Capture**:
   - `POST /api/v1/auth/register` with test client credentials. Assert HTTP 200/201 and capture session cookie.
2. **Step 2: Password Change & Re-authentication**:
   - `POST /api/v1/auth/change-password` with valid old/new password. Re-login with new password and assert HTTP 200.
3. **Step 3: Circadian Sleep Log Submission**:
   - `POST /api/v1/routine/log` with valid bedtime, wake time, and sunlight. Assert CAI score $\ge 80.0$ and streak increment.
4. **Step 4: Chrono-Pharmacology Caffeine Log**:
   - `POST /api/v1/caffeine/log` (Double Espresso, 128mg). Assert response contains residual calculation.
5. **Step 5: 24h Circadian Phase Timeline Query**:
   - `GET /api/v1/circadian/timeline`. Assert all 11 phase windows are present in the response.
6. **Step 6: Sleep Debt & Social Jetlag Calculation**:
   - `GET /api/v1/routine/sleep-debt`. Assert rolling 7-day cumulative debt and social jetlag delta are returned.
7. **Step 7: Milestone Badges Verification**:
   - `GET /api/v1/user/achievements`. Assert `FIRST_DAWN` and `ADENOSINE_DEFENDER` badges are unlocked.
8. **Step 8: CSV Routine History Export**:
   - `GET /api/v1/routine/export?format=csv`. Assert header `Content-Type: text/csv` and valid CSV rows.
9. **Step 9: JSON Routine History Export**:
   - `GET /api/v1/routine/export?format=json`. Assert header `Content-Type: application/json` and valid array.
10. **Step 10: JSON Schema Quarantine Guard Test**:
    - Pipe malformed JSON to `scripts/hermes_db_sync.sh`. Assert non-zero exit code (1) and `status='FAILED'` recorded in `sync_logs`.
11. **Step 11: Direct DB Sync Ingestion Test**:
    - Run `scripts/hermes_db_sync.sh scripts/sample_hermes_payload.json`. Assert exit code 0 and `status='SUCCESS'` in `sync_logs`.
12. **Step 12: Client Recommendation Protocol Query**:
    - `GET /api/v1/recommendations/today`. Assert morning solar protocol and caffeine cutoff window are returned.
13. **Step 13: Environmental Weather Adaptation Swap**:
    - `GET /api/v1/recommendations/swap?weather=rainy`. Assert indoor 10,000-lux lamp recommendation returned.
14. **Step 14: Client Hydration Tracking**:
    - `POST /api/v1/recommendations/hydration`. Assert water counter increments to 1 (`water_glasses_count = 1`).
15. **Step 15: NSDR / Breathwork Session Complete**:
    - `POST /api/v1/recommendations/nsdr-complete`. Assert `nsdr_completed = true`.
16. **Step 16: Admin Login & RBAC Rejection**:
    - Log in as seeded admin `admin@routinecraft.test` / `Admin123!`. Assert regular client gets HTTP 403 on `/admin`.
17. **Step 17: Admin Backoffice KPI Statistics**:
    - `GET /api/v1/admin/stats`. Assert HTTP 200 with platform metrics and 5-chronotype demographic distribution.
18. **Step 18: Admin Specialist Plan Override**:
    - `POST /admin/plans/{id}/override` with customized advice. Assert `is_overridden = true`.
19. **Step 19: Admin User Inspection Dossier**:
    - `GET /api/v1/admin/users/{id}`. Assert complete user drilldown (routine logs, caffeine logs, badges, SRI).
20. **Step 20: Admin User Status Toggle**:
    - `POST /admin/users/{id}/toggle-status`. Assert status toggles to `SUSPENDED` and back to `ACTIVE`.
21. **Step 21: Admin Platform Analytics View**:
    - `GET /admin/analytics`. Assert HTTP 200 and rendered HTML contains SRI distribution.
22. **Step 22: Admin System Health & Backup Trigger**:
    - `GET /admin/system` (HTTP 200) and `POST /admin/system/backup`. Assert `.sql.gz` archive created in `backups/`.
23. **Step 23: Complete Page Inventory Audit**:
    - Curl all 8 client pages (`/`, `/login`, `/register`, `/dashboard`, `/history`, `/caffeine`, `/protocols`, `/achievements`, `/profile`) and 7 admin pages (`/admin`, `/admin/plans`, `/admin/users`, `/admin/analytics`, `/admin/sync-logs`, `/admin/system`). Assert all return `HTTP 200 OK`.
24. **Step 24: Rate Limiter Brute-Force Test**:
    - Send 6 consecutive rapid failed login requests to `/api/v1/auth/login`. Assert 6th request triggers `HTTP 429 Too Many Requests` with `Retry-After` header.
25. **Step 25: Sync Duration Telemetry Verification**:
    - Query PostgreSQL: `SELECT duration_ms FROM sync_logs ORDER BY executed_at DESC LIMIT 1;`. Assert `duration_ms >= 0`.

- Script returns `exit 0` only if all 25 steps pass!

---

## 5. DOCUMENTATION REQUIREMENTS
- **`README.md`**: Complete system architecture, quick start commands, API references, mathematical invariants, and deployment guidelines.
- **`EXECUTION_SUMMARY.md`**: Record of verification execution, active host ports, container health proof, and handover notes.

---

## 6. DELIVERY DISPATCH
After successful verification, dispatch final notification:
```bash
hermes notify --deliver "${HERMES_DELIVERY_TARGET:-telegram:-1003823512531:39}"   "RoutineCraft v1.0 deployment complete! All 25 smoke tests passed GREEN. Ports: DB $DB_PORT, Web $APP_PORT."
```

---

## 7. OWNED FILES & BOUNDARIES
- **Owned**: `scripts/setup_env.sh`, `verify.sh`, `README.md`, `EXECUTION_SUMMARY.md`
- **Forbidden**: `internal/*`, `migrations/*`

## 8. EXIT PROTOCOL
Output valid JSON adhering to `contracts/task_output.schema.json`.
