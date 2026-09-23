# TASK SPECIFICATION: 01_backend (backend-agent)
# ROLE: Backend Systems Architect & Database Engineer
# TARGET BRANCH: feat/backend-core
# DEPENDENCIES: [] (Initial bootstrap)
# MODEL TIER: flagship-reasoning

## 1. OBJECTIVE
Implement the complete backend architecture, connection pooling, database migrations, business services, Chi routing tree, and unit tests for RoutineCraft.

---

## 2. DATABASE SCHEMA & DDL SPECIFICATION (`migrations/001_init_schema.sql`)

### 2.1 Table Definitions & Constraints
```sql
-- 1. Users Table (RBAC, Chronotypes, Biometric Baseline & Streaks)
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    role VARCHAR(20) DEFAULT 'CLIENT' NOT NULL CHECK (role IN ('CLIENT', 'ADMIN')),
    chronotype VARCHAR(30) DEFAULT 'STANDARD_DIURNAL' CHECK (chronotype IN ('EARLY_LARK', 'STANDARD_DIURNAL', 'LATE_OWL', 'SHIFT_WORKER', 'BURNOUT_RECOVERY')),
    typical_wake_time TIME DEFAULT '07:00:00',
    typical_bed_time TIME DEFAULT '23:00:00',
    starting_consistency_pct NUMERIC(5,2) DEFAULT 50.0 CHECK (starting_consistency_pct >= 0.0 AND starting_consistency_pct <= 100.0),
    target_consistency_pct NUMERIC(5,2) DEFAULT 90.0 CHECK (target_consistency_pct >= 0.0 AND target_consistency_pct <= 100.0),
    habits_checklist TEXT[] DEFAULT '{}',
    current_streak INT DEFAULT 0,
    max_streak INT DEFAULT 0,
    last_activity_date DATE,
    is_active BOOLEAN DEFAULT TRUE NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_users_role ON users(role);
CREATE INDEX IF NOT EXISTS idx_users_active ON users(is_active);
CREATE INDEX IF NOT EXISTS idx_users_email_lower ON users(LOWER(email));

-- 2. Routine Logs Table (Sleep Architecture, Solar Lux & Alignment Index)
CREATE TABLE IF NOT EXISTS routine_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    bed_time TIMESTAMPTZ NOT NULL,
    wake_time TIMESTAMPTZ NOT NULL,
    sleep_duration_hours NUMERIC(4,2) NOT NULL CHECK (sleep_duration_hours >= 1.0 AND sleep_duration_hours <= 18.0),
    sunlight_exposure_mins INT DEFAULT 15 CHECK (sunlight_exposure_mins >= 0 AND sunlight_exposure_mins <= 240),
    sleep_quality_rating INT CHECK (sleep_quality_rating >= 1 AND sleep_quality_rating <= 10),
    energy_rating INT DEFAULT 7 CHECK (energy_rating >= 1 AND energy_rating <= 10),
    alignment_score NUMERIC(4,1) NOT NULL CHECK (alignment_score >= 0.0 AND alignment_score <= 100.0),
    alignment_category VARCHAR(30) NOT NULL,
    notes TEXT,
    logged_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_routine_logs_user_logged ON routine_logs(user_id, logged_at DESC);

-- 3. Caffeine Logs Table (Chrono-Pharmacology & Bedtime Residual)
CREATE TABLE IF NOT EXISTS caffeine_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    beverage_name VARCHAR(100) NOT NULL,
    caffeine_amount_mg INT NOT NULL CHECK (caffeine_amount_mg >= 0 AND caffeine_amount_mg <= 1000),
    consumed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    estimated_bedtime_residual_mg NUMERIC(5,1) DEFAULT 0.0,
    created_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_caffeine_logs_user_consumed ON caffeine_logs(user_id, consumed_at DESC);

-- 4. Daily Circadian Plans Table (Hermes AI Research Ingestion)
CREATE TABLE IF NOT EXISTS daily_circadian_plans (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    plan_date DATE NOT NULL,
    chronotype VARCHAR(30) NOT NULL,
    morning_protocol JSONB NOT NULL,
    caffeine_window JSONB NOT NULL,
    evening_winddown JSONB NOT NULL,
    substitutions JSONB NOT NULL,
    source_summary TEXT,
    is_overridden BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    CONSTRAINT uq_plan_date_chronotype UNIQUE(plan_date, chronotype)
);
CREATE INDEX IF NOT EXISTS idx_circadian_plans_cat_date ON daily_circadian_plans(chronotype, plan_date DESC);

-- 5. User Daily Progress Table (Habit Tracking, Hydration & NSDR)
CREATE TABLE IF NOT EXISTS user_daily_progress (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    plan_id UUID REFERENCES daily_circadian_plans(id) ON DELETE SET NULL,
    progress_date DATE NOT NULL,
    protocols_completed JSONB DEFAULT '[]'::jsonb,
    evening_winddown_completed BOOLEAN DEFAULT FALSE,
    nsdr_completed BOOLEAN DEFAULT FALSE,
    water_glasses_count INT DEFAULT 0 CHECK (water_glasses_count >= 0 AND water_glasses_count <= 20),
    water_intake_liters NUMERIC(3,1) DEFAULT 0.0,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    CONSTRAINT uq_user_progress_date UNIQUE(user_id, progress_date)
);
CREATE INDEX IF NOT EXISTS idx_user_progress_date ON user_daily_progress(user_id, progress_date DESC);
CREATE INDEX IF NOT EXISTS idx_user_progress_plan ON user_daily_progress(plan_id);

-- 6. User Achievements Table (Milestone Gamification Badges)
CREATE TABLE IF NOT EXISTS user_achievements (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    badge_code VARCHAR(50) NOT NULL,
    badge_title VARCHAR(100) NOT NULL,
    badge_description TEXT,
    badge_icon VARCHAR(10) NOT NULL,
    unlocked_at TIMESTAMPTZ DEFAULT NOW(),
    CONSTRAINT uq_user_badge UNIQUE(user_id, badge_code)
);
CREATE INDEX IF NOT EXISTS idx_user_achievements_user ON user_achievements(user_id);

-- 7. Sync Logs Table (Hermes AI Audit & Duration Telemetry)
CREATE TABLE IF NOT EXISTS sync_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    sync_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL,
    trigger_type VARCHAR(20) DEFAULT 'CRON' CHECK (trigger_type IN ('CRON', 'MANUAL_ADMIN')),
    categories_updated INT DEFAULT 0,
    duration_ms INT DEFAULT 0,
    details TEXT,
    executed_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_sync_logs_executed ON sync_logs(executed_at DESC);
```

---

## 3. SEED SPECIFICATION (`migrations/002_circadian_knowledge_seed.sql`)

### 3.1 Pre-Seeded Default Accounts
1. **System Administrator**:
   - Email: `admin@routinecraft.test`
   - Password: `Admin123!` (Bcrypt hash cost 12: `$2a$12$e8s3Y5oG4kY1w9QoO5K2..`)
   - Role: `ADMIN`
   - Full Name: `System Administrator`
2. **Demonstration Client User**:
   - Email: `user@routinecraft.test`
   - Password: `User123!` (Bcrypt hash cost 12: `$2a$12$6z3gB.e7yL3rV0...`)
   - Role: `CLIENT`
   - Full Name: `Elena Vance`
   - Chronotype: `EARLY_LARK`
   - Typical Wake Time: `06:00:00`, Typical Bed Time: `22:00:00`
   - Consistency: Starting `50.0%`, Target `90.0%`
   - Habits: `{"Morning Lux", "Delayed Caffeine", "Midday Sun", "Screen Curfew"}`
   - Streak: Current `7`, Max `14`
   - Historical Logs: 14 consecutive days of realistic `routine_logs` (sleep duration 7.2h - 8.5h, alignment scores 82.0 - 94.0).
   - Pre-seeded Caffeine Logs: Morning cortisols and delayed espresso records.
   - Pre-seeded Achievements: `FIRST_DAWN`, `SOLAR_STREAK_7`, `ADENOSINE_DEFENDER`.

### 3.2 7-Day Chronobiology Protocol Catalog (5 Chronotypes)
Pre-seed `daily_circadian_plans` across 7 days (`CURRENT_DATE - INTERVAL '3 days'` to `CURRENT_DATE + INTERVAL '3 days'`) for all 5 chronotypes:
- `EARLY_LARK`
- `STANDARD_DIURNAL`
- `LATE_OWL`
- `SHIFT_WORKER`
- `BURNOUT_RECOVERY`

---

## 4. MATHEMATICAL & BIOLOGICAL SERVICE MODELS (`internal/service/`)

### 4.1 Circadian Alignment Index (CAI, 0-100) — `circadian_service.go`
- **Total Score Formula**:
  $$\text{CAI} = S_{\text{duration}} + S_{\text{lux}} + S_{\text{regularity}} + S_{\text{quality}} + S_{\text{caffeine}}$$
- **Subscore Components**:
  1. Sleep Duration (35 pts):
     - >= 7.5h and <= 8.5h: 35 pts
     - 7.0h - 7.4h or 8.6h - 9.0h: 30 pts
     - 6.0h - 6.9h: 20 pts
     - < 6.0h: 10 pts (0 pts if < 4.0h)
  2. Morning Sunlight (25 pts):
     - >= 20 mins: 25 pts
     - 15 - 19 mins: 20 pts
     - 10 - 14 mins: 15 pts
     - 5 - 9 mins: 10 pts
     - < 5 mins: 0 pts
  3. Wake Regularity (20 pts):
     - Variance vs typical wake time <= 15 mins: 20 pts
     - Variance <= 30 mins: 16 pts
     - Variance <= 60 mins: 10 pts
     - Variance > 60 mins: 5 pts
  4. Sleep Quality (10 pts):
     - Rating 1-10 scaled directly (rating * 1.0 pt)
  5. Caffeine Cutoff Discipline (10 pts):
     - Zero caffeine consumed past cutoff (T_bed - 9.5h): 10 pts
     - Any caffeine logged past cutoff: 0 pts
- **Classification Bands**:
  - 0.0 - 49.9: `Severe Misalignment`
  - 50.0 - 64.9: `Moderate Phase Lag`
  - 65.0 - 79.9: `Fair Alignment`
  - 80.0 - 89.9: `High Synchrony`
  - 90.0 - 100.0: `Peak Circadian Flow`

### 4.2 Chrono-Pharmacology Caffeine Decay Kinetics — `caffeine_service.go`
- Half-life formula ($t_{1/2} = 5.5\text{ hours}$):
  $$C(t) = C_0 \times 0.5^{(\Delta t / 5.5)}$$
  Where $\Delta t$ is elapsed hours from consumption time to target evaluation time (bedtime).
- Bedtime residual risk classification:
  - < 25.0 mg: `SAFE` (Minimal Slow-Wave Sleep disruption)
  - 25.0 - 50.0 mg: `WARNING` (Mild SWS Fragmentation)
  - > 50.0 mg: `SEVERE` (Deep Slow-Wave Sleep Suppression)
- Beverage Caffeine Presets:
  - Espresso: 64 mg
  - Double Espresso: 128 mg
  - Drip Coffee: 120 mg
  - Cold Brew: 200 mg
  - Matcha Green Tea: 70 mg
  - Black Tea: 45 mg
  - Energy Drink: 150 mg

### 4.3 3-State Routine Streak Machine — `circadian_service.go`
- **State Transition Logic**:
  1. `Same-day Log`: If user already logged on `CURRENT_DATE`, keep `current_streak` unchanged (idempotent).
  2. `Consecutive-day Log`: If last activity date was `CURRENT_DATE - 1`, increment `current_streak = current_streak + 1`. If `current_streak > max_streak`, update `max_streak`.
  3. `Missed-day Reset`: If last activity date was earlier than `CURRENT_DATE - 1`, reset `current_streak = 1`.

### 4.4 Sleep Debt & Social Jetlag Engine — `sleep_debt_service.go`
- **7-Day Cumulative Sleep Debt**:
  $$\text{Debt} = \max\left(0, \sum_{i=1}^{7} (8.0 - \text{sleep\_duration}_i)\right)$$
- **Social Jetlag (Mid-sleep delta between work days and free days)**:
  $$\Delta \text{MS} = |\text{MSW} - \text{MSF}|$$
  Where $\text{MS} = \text{Bedtime} + (\text{Sleep Duration} / 2)$.

### 4.5 Milestone Achievement Evaluator (12 Badges) — `achievement_service.go`
1. `FIRST_DAWN`: Unlocks upon 1st routine log record.
2. `SOLAR_STREAK_7`: Current streak >= 7.
3. `SOLAR_STREAK_30`: Current streak >= 30.
4. `ADENOSINE_DEFENDER`: Zero caffeine consumed past cutoff for 5 consecutive days.
5. `SCREEN_CURFEW_HERO`: Evening wind-down completed 7 consecutive days.
6. `DEEP_REST_CHAMPION`: 3 consecutive nights with duration >= 8.0h and quality >= 8.
7. `HALFWAY_HERO`: Current consistency >= starting + (target - starting) / 2.
8. `PEAK_CIRCADIAN`: Any log with alignment score >= 90.0.
9. `HYDRATION_MASTER`: 8 glasses of water logged for 7 consecutive days.
10. `NSDR_CALIBRATED`: 5 completed NSDR sessions recorded.
11. `WEATHER_ADAPTER`: Completed indoor weather adaptation swap.
12. `CIRCADIAN_SOVEREIGN`: Maintained Sleep Regularity Index >= 85.0 for 14 consecutive days.

### 4.6 Anti-Blank Card Query Fallback — `recommendation_service.go`
```sql
SELECT id, plan_date, chronotype, morning_protocol, caffeine_window, evening_winddown, substitutions, source_summary, is_overridden, updated_at
FROM daily_circadian_plans
WHERE chronotype = $1 AND plan_date <= CURRENT_DATE
ORDER BY plan_date DESC
LIMIT 1;
```
Guarantees the client dashboard never displays empty or broken recommendation cards.

---

## 5. CONNECTION POOLING & DATABASE LAYER (`internal/database/db.go`)
- `pgxpool.Config`:
  - `MaxConns = 25`
  - `MinConns = 5`
  - `MaxConnLifetime = 1h`
  - `MaxConnIdleTime = 30m`
  - `HealthCheckPeriod = 1m`
- Exponential backoff connection retry loop (10 retries: 1s, 2s, 4s, 8s...).
- Auto-migrations executing `migrations/*.sql` embedded via `//go:embed migrations/*.sql`.

---

## 6. HTTP ROUTING & MIDDLEWARE TREE (`internal/handlers/`)

### 6.1 Middleware Stack
- `SecurityHeadersMiddleware`:
  - `X-Content-Type-Options: nosniff`
  - `X-Frame-Options: DENY`
  - `X-XSS-Protection: 1; mode=block`
  - `Content-Security-Policy: default-src 'self' 'unsafe-inline' https://cdn.tailwindcss.com https://cdn.jsdelivr.net; img-src 'self' data:;`
- `RateLimiterMiddleware`:
  - In-memory sliding window for `/api/v1/auth/login` and `/api/v1/auth/change-password`.
  - Max 5 requests/minute per client IP.
  - 6th request triggers `HTTP 429 Too Many Requests` with header `Retry-After: 60`.
- `AuthMiddleware`:
  - Validates session JWT cookie `routinecraft_session` (`HttpOnly; SameSite=Lax; Path=/`).
  - Injects authenticated `User` claims into context.
- `RoleMiddleware("ADMIN")`:
  - Enforces `user.Role == "ADMIN"` on all `/admin/*` and `/api/v1/admin/*` routes.
  - Returns `HTTP 403 Forbidden` for non-admin users.

### 6.2 Chi Routes Registry
- Public & Health:
  - `GET /healthz` -> Liveness (HTTP 200)
  - `GET /readyz` -> Readiness (PostgreSQL `Ping(ctx)` returns HTTP 200)
- Client Pages:
  - `GET /` -> Page C1 Landing
  - `GET /login` & `GET /register` -> Page C2 Auth
  - `GET /dashboard` -> Page C3 Circadian Command Center
  - `GET /history` -> Page C4 Routine History & Trends
  - `GET /caffeine` -> Page C5 Chrono-Pharmacology Hub
  - `GET /protocols` -> Page C6 Protocols & Recovery Lab
  - `GET /achievements` -> Page C7 Milestone Trophy Room
  - `GET /profile` -> Page C8 Profile & Chronotype Settings
- Client REST/HTMX APIs:
  - `POST /api/v1/auth/register` (Rate Limited)
  - `POST /api/v1/auth/login` (Rate Limited)
  - `POST /api/v1/auth/logout`
  - `POST /api/v1/auth/change-password` (Rate Limited)
  - `GET /api/v1/user/profile` & `PUT /api/v1/user/profile`
  - `GET /api/v1/user/achievements`
  - `POST /api/v1/routine/preview` (Live HTMX calculation)
  - `POST /api/v1/routine/log`
  - `DELETE /api/v1/routine/{id}`
  - `GET /api/v1/routine/history`
  - `GET /api/v1/routine/sleep-debt`
  - `GET /api/v1/routine/export?format=csv`
  - `GET /api/v1/routine/export?format=json`
  - `GET /api/v1/circadian/timeline`
  - `POST /api/v1/caffeine/log`
  - `GET /api/v1/caffeine/status`
  - `GET /api/v1/recommendations/today`
  - `GET /api/v1/recommendations/swap?weather=...`
  - `POST /api/v1/recommendations/progress`
  - `POST /api/v1/recommendations/hydration`
  - `POST /api/v1/recommendations/nsdr-complete`
  - `POST /api/v1/recommendations/winddown-complete`
- Admin Pages:
  - `GET /admin` -> Page A1 Executive Dashboard
  - `GET /admin/plans` -> Page A2 Protocols Manager
  - `GET /admin/users` -> Page A3 User Directory
  - `GET /admin/users/{id}` -> Page A4 User Dossier
  - `GET /admin/analytics` -> Page A5 Chronobiology Analytics
  - `GET /admin/sync-logs` -> Page A6 Sync Operations
  - `GET /admin/system` -> Page A7 System Health & Backups
- Admin REST/HTMX Actions:
  - `POST /admin/plans/{id}/override`
  - `POST /admin/users/{id}/toggle-status`
  - `POST /admin/sync/trigger`
  - `POST /admin/system/backup`
  - `GET /admin/system/backup/download/{file}`
  - `GET /api/v1/admin/stats`
  - `GET /api/v1/admin/export?format=csv`

---

## 7. UNIT TEST SUITE REQUIREMENTS
- `internal/service/circadian_service_test.go`:
  - Test CAI calculation edge cases (all subscores at boundary values, peak flow >= 90, severe misalignment < 50).
  - Test streak machine: same day idempotent, consecutive day +1, skipped day reset to 1.
- `internal/service/caffeine_service_test.go`:
  - Test decay formula at 0h, 5.5h (half residual), 11.0h (quarter residual).
  - Test bedtime safety zone categorization (<25mg, 25-50mg, >50mg).
- `internal/service/sleep_debt_service_test.go`:
  - Test rolling 7-day cumulative debt calculation and social jetlag formula.
- `internal/handlers/auth_handler_test.go`:
  - Test password bcrypt hash and constant-time verification.
  - Test rate limiting sliding window (assert 6th request triggers 429).
- Ensure `go test -v ./...` executes with 100% pass GREEN.

---

## 8. OWNED FILES & BOUNDARIES
- **Owned**: `migrations/*.sql`, `internal/database/*.go`, `internal/service/*.go`, `internal/handlers/*.go`, `internal/models/*.go`, `main.go`, `go.mod`, `go.sum`
- **Forbidden**: `scripts/*`, `internal/templates/*`, `Dockerfile`, `docker-compose.yml`

## 9. EXIT PROTOCOL
Output valid JSON adhering to `contracts/task_output.schema.json`.
