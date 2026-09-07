-- Users table with roles, chronotype, consistency goals, and streaks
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

-- Historical routine & sleep logs with composite index for time-series lookups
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

-- Chrono-pharmacology caffeine ingestion tracking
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

-- Daily circadian recommendations per chronotype category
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

-- User daily compliance & habit progress (with 8-glass water counter & NSDR)
CREATE TABLE IF NOT EXISTS user_daily_progress (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    plan_id UUID REFERENCES daily_circadian_plans(id) ON DELETE SET NULL,
    progress_date DATE NOT NULL,
    protocols_completed JSONB DEFAULT '[]'::jsonb,
    evening_winddown_completed BOOLEAN DEFAULT FALSE,
    nsdr_completed BOOLEAN DEFAULT FALSE,
    water_glasses_count INT DEFAULT 0 CHECK (water_glasses_count >= 0 AND water_glasses_count <= 20),
    water_intake_liters NUMERIC(3,1) DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    CONSTRAINT uq_user_progress_date UNIQUE(user_id, progress_date)
);
CREATE INDEX IF NOT EXISTS idx_user_progress_date ON user_daily_progress(user_id, progress_date DESC);
CREATE INDEX IF NOT EXISTS idx_user_progress_plan ON user_daily_progress(plan_id);

-- Milestone achievement badges unlocked by users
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

-- Audit trail of Hermes sync executions with duration telemetry
CREATE TABLE IF NOT EXISTS sync_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    sync_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL,
    trigger_type VARCHAR(20) DEFAULT 'CRON' CHECK (trigger_type IN ('CRON', 'MANUAL_ADMIN')),
    categories_count INT DEFAULT 5,
    duration_ms INT DEFAULT 0,
    details TEXT,
    executed_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_sync_logs_executed ON sync_logs(executed_at DESC);
