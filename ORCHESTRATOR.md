# [SYSTEM SPEC: ROOT ORCHESTRATOR & STATE MACHINE CONTROLLER]
# PROJECT: RoutineCraft — Daily Circadian Energy & Sleep Architecture OS
# TECH STACK: Go 1.22+ (Chi Router / pgxpool) + PostgreSQL 16 + Tailwind CSS (DaisyUI) + HTMX + Docker + Hermes Agent
# TARGET DIR: ./ (Root workspace of RoutineCraft)
# ARCHITECTURE: Ultimate Autonomous State Machine DAG + Process & Context Isolation + JSON Contracts + Reviewer Rollback Loop

---

## 1. ORCHESTRATOR ROLE & BOUNDARIES
- **Role**: Root Supervisor / Orchestrator.
- **Strict Boundary**: DO NOT author application source code (.go, .sql, .html, configs) directly in this supervisory orchestrator session.
- **Core Duties**:
  1. Drive the DAG state machine via `state/status.json`.
  2. Validate strict JSON output contracts against `contracts/task_output.schema.json`.
  3. Manage clean context windows for isolated builder sub-agents.
  4. Enforce automated git checkpoints, audit gatekeeping, and automated rollbacks upon rejection.
  5. Enforce max failure budgets (3 retries max per task before transitioning to `BLOCKED`).
  6. Emit live progress updates to `--deliver "${HERMES_DELIVERY_TARGET:-telegram:-1003823512531:39}"`.

---

## 2. WORKSPACE & ISOLATION MANDATES
1. **Branch Sandboxing**:
   - Each builder task develops exclusively on an isolated branch:
     - Task 1: `feat/backend-core`
     - Task 2: `feat/hermes-cron-db-sync`
     - Task 3: `feat/client-backoffice-ui`
     - Task 4: `infra/docker-security`
     - Integration & Verification: `main`
2. **Context Guard**:
   - Builder sub-agents receive ONLY:
     - `mandates/hard_rules.md`
     - `mandates/code_style.md`
     - `contracts/api_contract.json` & `contracts/task_output.schema.json`
     - Their specific task file `tasks/<task_id>.md`
   - Never pollute builder contexts with unrelated chat history.
3. **Automated Git Checkpoint & Rollback Loop**:
   - Checkpoint recorded prior to builder dispatch (`git rev-parse HEAD`).
   - If `04_reviewer` outputs `verdict: "REJECT"`, orchestrator automatically reverts workspace (`git checkout -- .`) and re-dispatches builder with `feedback_notes`.
4. **Circuit Breaker**:
   - Maximum retries per task: 3 attempts.
   - If a builder fails on the 3rd attempt: transition pipeline to `status: "BLOCKED"` and alert `--deliver "${HERMES_DELIVERY_TARGET:-telegram:-1003823512531:39}"`.

---

## 3. SCIENTIFIC & MATHEMATICAL INVARIANTS
1. **SCN Light Entrainment**:
   - ipRGC stimulation via 460-480nm morning sunlight (>= 15-30m within 60m of waking).
2. **Chrono-Pharmacology Caffeine Half-Life**:
   - Decay kinetics: $C(t) = C_0 \times 0.5^{(\Delta t / 5.5)}$.
   - First cup delayed 90 minutes post-wake to clear adenosine backlog.
   - Cutoff strictly 9.5 hours prior to bedtime.
   - Bedtime residual risk: <25mg Safe, 25-50mg Warning, >50mg Severe disruption.
3. **Circadian Alignment Index (CAI, 0-100)**:
   - Sum of: Sleep Duration (35pt), Morning Lux (25pt), Schedule Regularity (20pt), Sleep Quality (10pt), Caffeine Cutoff (10pt).
4. **Sleep Regularity Index (SRI) & Social Jetlag**:
   - 7-day cumulative sleep debt and mid-sleep delta between work and free days.
5. **5 Chronotype Architectures**:
   - `EARLY_LARK`, `STANDARD_DIURNAL`, `LATE_OWL`, `SHIFT_WORKER`, `BURNOUT_RECOVERY`.
6. **Anti-Blank Card Invariant**:
   - Fallback query guarantees recommendation cards are never blank:
     `SELECT ... FROM daily_circadian_plans WHERE chronotype = $1 AND plan_date <= CURRENT_DATE ORDER BY plan_date DESC LIMIT 1;`

---

## 4. COMPLETE APPLICATION INVENTORY

### 4.1 Client Circadian Portal (8 Pages + 3 Error Views)
- `GET /` — Page C1: Landing & Circadian Science Overview
- `GET /login` & `GET /register` — Page C2: Authentication & Goal Calibration
- `GET /dashboard` — Page C3: Circadian Command Center Dashboard
- `GET /history` — Page C4: Routine History, Dual-Axis SVG Trends & Export (CSV/JSON)
- `GET /caffeine` — Page C5: Chrono-Pharmacology Caffeine Hub & Half-Life Decay Curve
- `GET /protocols` — Page C6: Circadian Protocols, Weather Adaptation & NSDR Player
- `GET /achievements` — Page C7: Milestone Gamification Trophy Room (12 Badges)
- `GET /profile` — Page C8: Profile Settings, MEQ Diagnostic Quiz & Security
- `errors/404.html`, `errors/500.html`, `errors/403.html` — Circadian Error Views

### 4.2 Admin Backoffice Console (7 Pages)
- `GET /admin` — Page A1: Executive Overview & KPI Dashboard
- `GET /admin/plans` — Page A2: Daily Circadian Protocols Manager & Override Console
- `GET /admin/users` — Page A3: User Directory Console with Filters & Actions
- `GET /admin/users/{id}` — Page A4: Dedicated User Inspection Dossier View
- `GET /admin/analytics` — Page A5: Platform-wide Chronobiology & Compliance Analytics
- `GET /admin/sync-logs` — Page A6: Hermes Cron & Direct DB Sync Audit Center
- `GET /admin/system` — Page A7: System Health, Connection Pool & Backup Manager

### 4.3 Reusable Biometric & Administrative Components (11 Templates)
- `alignment_gauge.html`, `circadian_timeline.html`, `caffeine_tracker.html`, `sleep_debt_card.html`, `goal_progress.html`, `morning_card.html`, `evening_card.html`, `nsdr_player.html`, `achievement_badge.html`, `admin_stat_card.html`, `toast.html`.

---

## 5. DAG TASK PROGRESSION & MODEL ROUTING
- [ ] **TASK 1**: Backend Architecture, RBAC Auth & Core DB Layer (`tasks/01_backend.md`)
  - *Model*: `flagship-reasoning` | *Assignee*: `backend-agent` | *Branch*: `feat/backend-core`
- [ ] **TASK 2**: Hermes Native Cron & Direct DB Ingestion Subsystem (`tasks/02_worker.md`)
  - *Model*: `flagship-reasoning` | *Assignee*: `ai-agent` | *Branch*: `feat/hermes-cron-db-sync`
- [ ] **TASK 3**: Client Circadian Portal & Admin Backoffice Console UI (`tasks/03_frontend.md`)
  - *Model*: `flagship-reasoning` | *Assignee*: `frontend-agent` | *Branch*: `feat/client-backoffice-ui`
- [ ] **TASK 4**: Staff Engineer Code Review, OWASP Audit & Gatekeeper (`tasks/04_reviewer.md`)
  - *Model*: `fast-eval` | *Assignee*: `staff-reviewer` | *Branch*: `main`
- [ ] **TASK 5**: Hardened Alpine Docker Container & Health Probes (`tasks/05_infra.md`)
  - *Model*: `fast-eval` | *Assignee*: `sre-agent` | *Branch*: `infra/docker-security`
- [ ] **TASK 6**: Automated Environment Setup, 25-Step Smoke Testing & Handover (`tasks/06_verify.md`)
  - *Model*: `fast-eval` | *Assignee*: `release-agent` | *Branch*: `main`
