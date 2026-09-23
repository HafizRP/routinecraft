# TASK SPECIFICATION: 03_frontend (frontend-agent)
# ROLE: Frontend UI/UX & HTMX Interaction Engineer
# TARGET BRANCH: feat/client-backoffice-ui
# DEPENDENCIES: [01_backend]
# MODEL TIER: flagship-reasoning

## 1. OBJECTIVE
Implement the complete dual-interface application: 8 dedicated Client Portal views (C1-C8), 7 dedicated Admin Backoffice views (A1-A7), 3 circadian error pages, 11 reusable biometric SVG components, and reactive HTMX interactions for RoutineCraft.

---

## 2. DESIGN SYSTEM & VISUAL TOKENS

### 2.1 Client Portal Palette & Tokens (Solar Dawn to Deep Twilight)
- **Primary Color**: Solar Gold (`#F59E0B`), Morning Sun (`#FBBF24`), Deep Indigo (`#4F46E5`), Dark Twilight Slate (`#0F172A`), Soft Dawn Glow (`#FFFBEB`).
- **Status Accents**: Electric Cyan (`#06B6D4`), Adenosine Amber (`#D97706`), Melatonin Purple (`#8B5CF6`), Restorative Emerald (`#10B981`).
- **Card Surfaces**: Glassmorphic dark styling: `backdrop-blur-md bg-slate-900/80 border border-amber-500/20 shadow-lg rounded-2xl`.
- **Responsive Layout**: Mobile-first responsive grid (390px mobile to 1440px desktop) with sticky bottom navigation on mobile viewports and clean top navbar on desktop.

### 2.2 Admin Backoffice Palette & Tokens (Executive Dark Slate)
- **Primary Palette**: Deep Executive Slate (`#0F172A`), Card Surface (`#1E293B`), Border Slate (`#334155`), Brand Accent Amber/Indigo (`#F59E0B` / `#6366F1`).
- **Semantic Accents**: Success Emerald (`#10B981`), Warning Amber (`#F59E0B`), Danger Red (`#EF4444`).
- **Layout**: Collapsible left sidebar, persistent executive top header with admin profile, breadcrumbs, live system health badge, and real-time clock.

---

## 3. CLIENT PORTAL PAGES INVENTORY (C1 - C8)

### 3.1 Page C1: Landing & Circadian Science Overview (`GET /`)
- **File**: `internal/templates/client/landing.html`
- **Features**:
  1. *Hero Section*: High-converting headline ("Master Your Biology: The Circadian Architecture OS"), subheadline, and dual CTAs (`Start Your Calibration` -> `/register`, `Sign In` -> `/login`).
  2. *Interactive Wake-Time Demo Slider*: Visitors slide a wake-time range (e.g. `05:00` - `10:00`) and the UI renders all 11 circadian phase windows dynamically via embedded JavaScript without requiring an account.
  3. *Core Science Pillars*:
     - Photobiology & ipRGC solar timing (460-480nm morning sunlight).
     - Chrono-pharmacology & adenosine clearance (5.5h half-life caffeine decay).
     - Sleep architecture & Sleep Regularity Index (SRI).
     - Neural reset via Non-Sleep Deep Rest (NSDR) and physiological sigh.
  4. *Scientific Foundations Grid*: References from Stanford Sleep Medicine, Salk Institute Regulatory Biology, and Huberman Lab.

### 3.2 Page C2: Authentication & Goal Calibration (`GET /login` & `GET /register`)
- **File**: `internal/templates/client/auth.html`
- **Features**:
  1. *Tabbed Interface*: Toggle between Sign In and Registration.
  2. *Registration Form (`POST /api/v1/auth/register`)*:
     - Full Name, Email, Password with live visual complexity meter.
     - Chronotype selector chips (`EARLY_LARK`, `STANDARD_DIURNAL`, `LATE_OWL`, `SHIFT_WORKER`, `BURNOUT_RECOVERY`).
     - Typical wake time (`07:00`) and typical bedtime (`23:00`).
     - Baseline Consistency slider (20% - 100%) and Target Goal slider (50% - 100%).
  3. *Sign-In Form (`POST /api/v1/auth/login`)*:
     - Email & Password input with constant-time validation.
     - Remember Me session cookie toggle (`HttpOnly; SameSite=Lax`).
     - "Quick Demo Login" button for instant evaluation as Elena Vance.

### 3.3 Page C3: Circadian Command Center Dashboard (`GET /dashboard`)
- **File**: `internal/templates/client/dashboard.html`
- **Features**:
  1. *Header & Streak Flame Badge*:
     - Greeting: `Rise and shine, Elena!`, chronotype pill `🌅 Early Lark`.
     - Animated flame streak badge: `🔥 7-Day Routine Streak!`.
  2. *Dynamic SVG Radial Circadian Alignment Gauge*:
     - 5 colored sectors: Severe Misalignment (<50), Moderate Phase Lag (50-64), Fair Alignment (65-79), High Synchrony (80-89), Peak Flow (90-100).
     - Animated needle pointing to current CAI score (e.g. `86.5`).
     - Sub-score breakdown popover (Sleep Duration 35pts, Morning Sunlight 25pts, Wake Regularity 20pts, Sleep Quality 10pts, Caffeine Cutoff 10pts).
  3. *Interactive 24-Hour Visual Circadian Phase Clock*:
     - Visual dial displaying all 11 windows (Cortisol Peak, Lux Window, High Focus Deep Work, Reaction Time Peak, Cardiovascular Peak, Melatonin Onset, Screen Curfew, Sleep Window).
     - Current time indicator needle positioned in real-time.
  4. *Daily Protocols Checklist*:
     - Checkboxes for Morning Lux, Hydration, Midday Sun, Late Workout Curfew, Evening Wind-Down.
     - Submits completion via `POST /api/v1/recommendations/progress` with HTMX inline swap.
  5. *8-Glass Water Counter Component*:
     - Visual glass icons that increment/decrement via `POST /api/v1/recommendations/hydration`.
  6. *Quick Sleep Log Modal*:
     - Bedtime, Wake Time, Sunlight minutes, Sleep Quality (1-10), Energy Rating (1-10).
     - Live HTMX preview calculating duration and predicted alignment score (`POST /api/v1/routine/preview`).
     - Submission via `POST /api/v1/routine/log` updating dashboard stats.

### 3.4 Page C4: Routine History & Visual Trends (`GET /history`)
- **File**: `internal/templates/client/history.html`
- **Features**:
  1. *Dual-Axis SVG Sleep Duration & Alignment Trend Chart*:
     - Bars for sleep duration (hours) overlaid with polyline for CAI score (0-100).
  2. *Rolling 7-Day Sleep Debt & Social Jetlag Metric Cards*:
     - Visual gauge displaying cumulative debt (e.g. `2.4 hrs`) and recommended recovery strategy.
  3. *Filter Controls*: 7 Days, 30 Days, 90 Days, All History.
  4. *Chronological Logs Table*:
     - Date, Bedtime, Wake Time, Duration, Sunlight, Quality, Score, Alignment Category.
     - Inline delete button with confirmation: `hx-delete="/api/v1/routine/{id}"` with table row removal.
  5. *Export Buttons*:
     - CSV Download: `GET /api/v1/routine/export?format=csv`
     - JSON Download: `GET /api/v1/routine/export?format=json`

### 3.5 Page C5: Chrono-Pharmacology Caffeine & Adenosine Hub (`GET /caffeine`)
- **File**: `internal/templates/client/caffeine.html`
- **Features**:
  1. *Mathematical Half-Life Decay Curve SVG*:
     - Plots residual caffeine levels from morning intake through bedtime ($t_{1/2} = 5.5	ext{ hours}$).
  2. *Bedtime Impact Safety Zone Gauge*:
     - `< 25 mg`: 🟢 Safe Deep Sleep Zone (Minimal SWS disruption).
     - `25 - 50 mg`: 🟡 Mild Slow-Wave Sleep Fragmentation Warning.
     - `> 50 mg`: 🔴 Severe Slow-Wave Sleep Suppression Warning.
  3. *Quick Beverage Logger*:
     - Preset buttons: Espresso (64mg), Double Espresso (128mg), Drip Coffee (120mg), Cold Brew (200mg), Matcha (70mg), Black Tea (45mg), Energy Drink (150mg), Custom input.
     - Submits via `POST /api/v1/caffeine/log` with instantaneous graph update.
  4. *Today's Ingestion Timeline*:
     - Chronological list of today's logged beverages with timestamps and residual calculations.
  5. *Adenosine Cutoff Countdown*:
     - Visual timer counting down to cutoff ($T_{	ext{wake}} + 9.5	ext{h}$).

### 3.6 Page C6: Circadian Protocols & Recovery Lab (`GET /protocols`)
- **File**: `internal/templates/client/protocols.html`
- **Features**:
  1. *Master Protocol Catalog*: Chronotype-tailored morning, midday, and evening directives.
  2. *Interactive Weather Adaptation Selector*:
     - Toggle: `☀️ Sunny`, `⛅ Overcast`, `🌧️ Rainy/Winter`, `🏢 Indoor Worker`.
     - Swapping updates protocol text and lux guidance via `hx-get="/api/v1/recommendations/swap?weather=..."`.
  3. *Integrated NSDR (Non-Sleep Deep Rest) Audio Player*:
     - 10-minute and 20-minute guided neural reset audio players.
     - Single-click completion button: `POST /api/v1/recommendations/nsdr-complete`.
  4. *Interactive Physiological Sigh Breathwork Pacer*:
     - Visual SVG expanding and contracting breathing pacer guiding the 2-inhale, 1-slow-exhale autonomous nervous system reset.

### 3.7 Page C7: Milestone Gamification Trophy Room (`GET /achievements`)
- **File**: `internal/templates/client/achievements.html`
- **Features**:
  1. *12 Milestone Badges Grid*:
     - `FIRST_DAWN`, `SOLAR_STREAK_7`, `SOLAR_STREAK_30`, `ADENOSINE_DEFENDER`, `SCREEN_CURFEW_HERO`, `DEEP_REST_CHAMPION`, `HALFWAY_HERO`, `PEAK_CIRCADIAN`, `HYDRATION_MASTER`, `NSDR_CALIBRATED`, `WEATHER_ADAPTER`, `CIRCADIAN_SOVEREIGN`.
  2. *Badge Visual States*:
     - Unlocked: Glowing gold border, colored icon, unlock timestamp.
     - Locked: Slate border, grayscale icon, exact progress bar toward unlock requirement.

### 3.8 Page C8: Profile, Chronotype Settings & Security (`GET /profile`)
- **File**: `internal/templates/client/profile.html`
- **Features**:
  1. *Profile & Chronotype Editor*:
     - Chronotype selector chips, typical bedtime/wake time, consistency goal sliders.
     - Submits to `PUT /api/v1/user/profile`.
  2. *Morningness-Eveningness Questionnaire (MEQ) Mini-Quiz*:
     - 5 diagnostic questions assessing chronobiology and calculating recommended chronotype.
  3. *Circadian Habits Checklist*:
     - Selectable checkboxes saved to `users.habits_checklist`.
  4. *Account Security (Change Password)*:
     - Form: Current Password, New Password, Confirm Password submitting to `POST /api/v1/auth/change-password` (rate limited).

### 3.9 Circadian Error Pages (`internal/templates/client/errors/`)
- `404.html`: "Desynchronized Phase — Page Not Found"
- `500.html`: "Internal Circadian Disruption — 500"
- `403.html`: "Circadian Gate — Unauthorized 403"

---

## 4. ADMIN BACKOFFICE PAGES INVENTORY (A1 - A7)

### 4.1 Page A1: Executive Overview & KPI Dashboard (`GET /admin`)
- **File**: `internal/templates/admin/dashboard.html`
- **Features**:
  1. *6 Top Executive KPI Cards*:
     - Total Users: `COUNT(*) FROM users WHERE role = 'CLIENT'`
     - Active Today: `COUNT(DISTINCT user_id) active today`
     - Platform Avg Alignment: `AVG(alignment_score) latest per user`
     - Cumulative Sleep Debt: `AVG(sleep_debt) past 7 days`
     - Total Routine Logs: `COUNT(*) FROM routine_logs`
     - Overridden Protocols: `COUNT(*) FROM daily_circadian_plans WHERE is_overridden = TRUE`
  2. *5-Chronotype Demographic Distribution Bar Chart*:
     - Horizontal progress bars showing user counts and average CAI score per chronotype.
  3. *Hermes AI Sync Status Widget*:
     - Status indicator (`● SYNC ACTIVE`), last sync timestamp, next cron run, active plans count.

### 4.2 Page A2: Daily Circadian Protocols Manager (`GET /admin/plans`)
- **File**: `internal/templates/admin/plans.html`
- **Features**:
  1. *Filter Controls*: Plan Date picker and Chronotype category dropdown.
  2. *Protocol Master Grid*:
     - Date, Chronotype, Morning Solar Guidance, Caffeine Cutoff, Evening Winddown, Source, Status (`AI-Generated` vs `Overridden`).
  3. *Specialist Protocol Override Modal*:
     - Form to override morning protocol, caffeine window, or evening wind-down.
     - Submits to `POST /admin/plans/{id}/override` setting `is_overridden = true`.

### 4.3 Page A3: User Directory Console (`GET /admin/users`)
- **File**: `internal/templates/admin/users.html`
- **Features**:
  1. *Search & Filter Bar*: Search by email or full name; filter by Role (`CLIENT`/`ADMIN`) and Status (`ACTIVE`/`SUSPENDED`).
  2. *User Table*: Full Name, Email, Chronotype, Streak, Alignment Score, Status badge.
  3. *Actions*:
     - "Inspect Dossier" button navigating to `/admin/users/{id}`.
     - Inline Status Toggle: `POST /admin/users/{id}/toggle-status` with HTMX badge swap.
     - "Export Users CSV" button hitting `GET /api/v1/admin/export?format=csv`.

### 4.4 Page A4: Dedicated User Inspection Dossier (`GET /admin/users/{id}`)
- **File**: `internal/templates/admin/user_detail.html`
- **Features**:
  1. *User Header*: Profile details, chronotype, baseline vs target consistency, streaks.
  2. *14-Day Routine Logs Table*: Complete sleep duration, sunlight exposure, quality, alignment score.
  3. *Caffeine Logs Table*: Consumed drinks, timestamps, bedtime residual.
  4. *Unlocked Achievements List*: Unlocked badges with timestamps.
  5. *Sleep Regularity Index (SRI) & Social Jetlag Summary*.

### 4.5 Page A5: Chronobiology Analytics (`GET /admin/analytics`)
- **File**: `internal/templates/admin/analytics.html`
- **Features**:
  1. *SRI Distribution Histogram*: Platform-wide regularity distribution.
  2. *Day-of-Week Compliance Trend Chart*: Visual breakdown of sleep duration across Monday-Sunday.
  3. *3-Pillar Compliance Funnel*: Percentage compliance for Morning Solar Lux, Caffeine Cutoff, and Evening Wind-Down.

### 4.6 Page A6: Hermes Cron & Sync Operations (`GET /admin/sync-logs`)
- **File**: `internal/templates/admin/sync_logs.html`
- **Features**:
  1. *Sync Audit Table*: Sync Date, Status (`SUCCESS`/`FAILED`), Trigger (`CRON`/`MANUAL_ADMIN`), Categories Ingested, Duration (`duration_ms`), Execution Timestamp.
  2. *Quarantine Trace Viewer*: Detailed error modal displaying schema quarantine rejection reasons.
  3. *Live Sync Trigger*: "Trigger Live Sync" button making `POST /admin/sync/trigger` with HTMX response.

### 4.7 Page A7: System Health & Maintenance Console (`GET /admin/system`)
- **File**: `internal/templates/admin/system.html`
- **Features**:
  1. *Database Connection Pool Telemetry*: Active conns, idle conns, max conns, health check latency.
  2. *Container Monitor*: Health check status for `routinecraft_postgres` and `routinecraft_app`.
  3. *Host Port Verification*: Confirmation of bound ports `127.0.0.1:5438` (DB) and `8085` (App).
  4. *Database Backup Manager*:
     - Table of existing `.sql.gz` archives.
     - "Create Database Backup Now" button triggering `POST /admin/system/backup`.
     - Download links: `GET /admin/system/backup/download/{filename}`.
     - 7-day retention cleanup notice.

---

## 5. REUSABLE UI COMPONENTS (`internal/templates/components/`)
1. `alignment_gauge.html`: Dynamic SVG radial gauge with 5 colored sectors, needle, and sub-score popover.
2. `circadian_timeline.html`: Interactive 24-hour visual circadian phase clock and active window needle.
3. `caffeine_tracker.html`: Caffeine quick-logger, half-life decay gauge, and bedtime residual indicator.
4. `sleep_debt_card.html`: Rolling 7-day sleep debt metric and recovery strategy guidance.
5. `goal_progress.html`: Animated consistency goal progress bar and remaining delta badge.
6. `morning_card.html`: Solar light instructions, lux targets, water glasses, weather swap modal.
7. `evening_card.html`: Wind-down routine, screen curfew, bedroom temp, single-click complete.
8. `nsdr_player.html`: Interactive NSDR / Yoga Nidra player & Physiological Sigh breathwork pacer.
9. `achievement_badge.html`: Milestone achievement badges grid (12 badges).
10. `admin_stat_card.html`: Executive KPI metric card with percentage growth.
11. `toast.html`: Animated HTMX toast notification for alerts and sync feedback.

---

## 6. UX & HTMX PATTERNS
- Visual loading spinners on all form submissions (`hx-indicator`).
- Out-of-band updates (`hx-swap-oob="true"`) to `#toast-container` for live feedback alerts.
- Inline table row deletion with confirmation (`hx-confirm="Are you sure?"`).
- Mobile-first responsive CSS styling with embedded token fallbacks to ensure 100% visual fidelity in isolated containers without external network access.

---

## 7. OWNED FILES & BOUNDARIES
- **Owned**: `internal/templates/client/*.html`, `internal/templates/admin/*.html`, `internal/templates/components/*.html`, `internal/templates/client/errors/*.html`
- **Forbidden**: `internal/service/*`, `internal/database/*`, `scripts/*`, `Dockerfile`, `docker-compose.yml`

## 8. EXIT PROTOCOL
Output valid JSON adhering to `contracts/task_output.schema.json`.
