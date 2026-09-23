# RoutineCraft — Daily Circadian Energy & Sleep Architecture OS

Production-grade, zero-placeholder Circadian Entrainment & Chrono-Biology Operating System built with **Go 1.22+**, **PostgreSQL 16**, **Tailwind CSS / DaisyUI**, **HTMX**, and **Hermes Agent Native Scheduled Sync**.

---

## 1. ARCHITECTURE & TECH STACK
- **Language & Server**: Go 1.22+ with `go-chi/chi/v5` router and native Go standard library templates.
- **Database Layer**: PostgreSQL 16 with `jackc/pgx/v5/pgxpool` (connection pooling, exponential backoff retries, auto-migrations via `embed.FS`).
- **Frontend / UX**: HTML5 + Server-side rendered templates + Tailwind CSS + DaisyUI + HTMX for reactive out-of-band updates and instant inline swaps.
- **Biometric Visualizations**: Dynamic inline SVG (Radial Circadian Alignment Gauge, 24-hour visual phase clock, caffeine exponential half-life decay curve, dual-axis sleep duration & score trend chart).
- **Hermes Cron & Worker Subsystem**: Direct PostgreSQL sync script (`scripts/hermes_db_sync.sh`) with strict `jq` JSON schema quarantine guard, execution duration telemetry, automated backup utility (`scripts/db_backup.sh`), and Hermes cron registration (`scripts/hermes_cron_setup.sh`).
- **Containerization**: Multi-stage hardened Alpine Dockerfile running as non-root `USER appuser` (UID 10001). Isolated namespaced `docker-compose.yml` (`routinecraft`).

---

## 2. REPOSITORY STRUCTURE
```
routinecraft/
├── Dockerfile                      # Multi-stage hardened Alpine Dockerfile
├── docker-compose.yml              # Namespaced container configuration
├── .dockerignore                   # Docker context ignore rules
├── .env.example                    # Template environment variables
├── .gitignore                      # Git context ignore rules
├── .hermesignore                   # Hermes AI context ignore rules
├── run.sh                          # Master autonomous orchestrator launcher
├── verify.sh                       # 25-step non-interactive smoke test suite
├── ORCHESTRATOR.md                 # System state machine & DAG specification
├── FEATURES.md                     # Feature specifications & science matrix
├── contracts/
│   ├── api_contract.json           # Complete API and page route contract
│   └── task_output.schema.json     # Standardized JSON output schema
├── mandates/
│   ├── hard_rules.md               # 16 absolute operational mandates
│   └── code_style.md               # Mathematical formulas and code conventions
├── migrations/
│   ├── 001_create_schema.sql       # 7 core PostgreSQL DDL tables and indexes
│   └── 002_seed_data.sql           # Seed accounts, 7-day chronobiology catalog, logs
├── scripts/
│   ├── setup_env.sh                # Port conflict resolver & secret generator
│   ├── hermes_db_sync.sh           # Direct DB ingestion with jq quarantine guard
│   ├── hermes_cron_setup.sh        # Hermes native cron registration script
│   ├── hermes_sync_daily.sh        # Manual on-demand sync trigger script
│   ├── db_backup.sh                # Gzip database backup with 7-day retention
│   └── sample_hermes_payload.json  # Production sample 5-chronotype JSON payload
├── tasks/
│   ├── 01_backend.md               # Backend architecture & core DB layer spec
│   ├── 02_worker.md                # Hermes cron & direct DB sync spec
│   ├── 03_frontend.md              # Client (C1-C8) & Admin (A1-A7) UI spec
│   ├── 04_reviewer.md              # Staff engineer code review & gatekeeper spec
│   ├── 05_infra.md                 # Hardened Docker container & probes spec
│   └── 06_verify.md                # Environment setup & 25-step test suite spec
└── state/
    └── status.json                 # State machine progress tracker
```

---

## 3. SEEDED CREDENTIALS & HOST PORTS

### 3.1 Network Port Allocation
- **Database (PostgreSQL 16)**: `127.0.0.1:5438` (Strict localhost binding, auto-incremented if 5438 busy).
- **Web Application**: `http://127.0.0.1:8085` (Auto-incremented if 8085 busy).

### 3.2 Pre-Seeded Accounts
| Role | Email | Password | Details |
|---|---|---|---|
| **Admin** | `admin@routinecraft.test` | `Admin123!` | System Administrator with full backoffice access |
| **Client** | `user@routinecraft.test` | `User123!` | Elena Vance (`EARLY_LARK`), 14 routine logs, badges, caffeine history |

---

## 4. SCIENTIFIC INVARIANTS
1. **SCN Light Entrainment**: ipRGC stimulation via 460-480nm morning sunlight (>= 15-30m within 60m of waking).
2. **Caffeine Kinetics**: Half-life decay $C(t) = C_0 \times 0.5^{(\Delta t / 5.5)}$. Cutoff strictly 9.5 hours prior to bedtime. Bedtime residual: <25mg Safe, 25-50mg Warning, >50mg Severe disruption.
3. **Circadian Alignment Index (CAI, 0-100)**: Duration (35pt), Morning Lux (25pt), Regularity (20pt), Quality (10pt), Caffeine Cutoff (10pt).
4. **Sleep Regularity Index (SRI) & Social Jetlag**: Rolling 7-day cumulative sleep deficit and work/free day mid-sleep delta.
5. **Anti-Blank Card Invariant**: Fallback query ensures daily recommendations are never blank.

---

## 5. QUICK START & RUNNING
To initialize and launch the autonomous development pipeline:
```bash
./run.sh
```

To run the automated 25-step smoke test suite once containers are running:
```bash
./verify.sh
```
