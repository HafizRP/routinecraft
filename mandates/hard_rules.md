# [OPERATIONAL MANDATES & CODE INTEGRITY INVARIANTS]

1. ZERO HUMAN INTERVENTION & BACKGROUND AUTONOMY:
   - Do NOT ask questions, request confirmation, or halt execution. Solve all issues autonomously in the background.
2. WRITE DIRECTLY TO DISK:
   - Create and modify real files (.go, .sql, .html, configs, .sh) directly in `./`.
3. CONTEXT & HYGIENE GUARD:
   - `.gitignore` and `.hermesignore` must strictly ignore `node_modules/`, `.git/`, binaries, cache, docker volumes, `.env`, `*.pem`, `*.key`.
4. HERMES KANBAN & STATE MACHINE SYNCHRONIZATION:
   - Maintain `state/status.json` tracking phase progression, retries, and reviewer feedback notes.
   - Emit live progress reports to `--deliver "${HERMES_DELIVERY_TARGET:-telegram:-1003823512531:39}"`.
5. ZERO PLACEHOLDERS:
   - Strictly NO `TODO` comments, empty stubs, mock handlers without logic, or placeholder UI templates. All 8 client pages, 7 admin pages, and 3 error views must be production-complete.
6. GIT BRANCHING & GITHUB REMOTE SYNC:
   - System identity preserved (`git config user.name`/`email`).
   - If GitHub authenticated (`gh auth status` exit 0): Push feature branches, open PRs, review & squash-merge into `main`.
   - If local gatekeeper mode: Squash-merge feature branches locally into `main` after `04_reviewer` approvals.
7. DUAL INTERFACE ARCHITECTURE & STRICT RBAC:
   - Complete 8-page Client Portal (C1-C8) and 7-page Admin Console (A1-A7).
   - `/admin/*` protected by middleware checking `role == 'ADMIN'`; unauthorized requests return HTTP 403.
8. CREDENTIAL PROTECTION & PORT ISOLATION:
   - No hardcoded secrets in source code. `.env` strictly isolated.
   - PostgreSQL port bound to `127.0.0.1:${DB_PORT:-5438}:5432` (NEVER 0.0.0.0:5432 or default 5432).
   - Web App port bound to `${APP_PORT:-8085}:8080` (NEVER default 8080).
9. DIRECT DATABASE SYNC & JSON SCHEMA QUARANTINE GUARD:
   - Hermes Agent performs chronobiology research and inserts data directly into PostgreSQL (`daily_circadian_plans` and `sync_logs`).
   - `scripts/hermes_db_sync.sh` validates JSON with `jq` (syntax, 5 chronotypes, required keys) BEFORE executing SQL. If invalid: logs `status='FAILED'` to `sync_logs`, preserves existing data, and exits with code 1.
   - Parameterized SQL upsert (`ON CONFLICT (plan_date, chronotype) DO UPDATE...`).
   - Execution duration recorded in `duration_ms`.
10. AUTO-MIGRATION, CONNECTION POOL & GRACEFUL SHUTDOWN:
    - `pgxpool.Config`: `MaxConns=25`, `MinConns=5`, `MaxConnLifetime=1h`, `MaxConnIdleTime=30m`, `HealthCheckPeriod=1m`.
    - Exponential backoff retry loop (up to 10 retries).
    - Embedded auto-migrations using Go `embed.FS`.
    - Graceful shutdown trapping `SIGINT`/`SIGTERM` with 10-second timeout context.
11. SEED & QUERY FALLBACK RELIABILITY (ANTI-BLANK CARD):
    - Pre-seeded 7-day chronobiology catalog across all 5 chronotypes.
    - Pre-seeded Admin (`admin@routinecraft.test` / `Admin123!`) and Client (`user@routinecraft.test` / `User123!` / `Elena Vance` with 14 routine logs, caffeine logs, badges).
    - Graceful query degradation: `WHERE chronotype = $1 AND plan_date <= CURRENT_DATE ORDER BY plan_date DESC LIMIT 1`. Never display blank cards or 404s.
12. CONTAINER SECURITY (NON-ROOT RUNNER):
    - Multi-stage Dockerfile: Builder compiles with CGO disabled; Runner runs on `alpine:3.19` as non-root `USER appuser` (UID 10001).
13. APPLICATION SECURITY & CIRCADIAN INTEGRITY (OWASP TOP 10):
    - Input validation on all biometrics (Sleep: 1.0-18.0h, Sunlight: 0-240m, Quality: 1-10, Caffeine: 0-1000mg).
    - Bcrypt cost 12, constant-time comparison.
    - Rate limiting: In-memory sliding window on `/api/v1/auth/login` and `/api/v1/auth/change-password` (5 req/min/IP; returns HTTP 429 with `Retry-After: 60`).
    - Session cookies: `HttpOnly; SameSite=Lax; Path=/`. CSRF validation of `HX-Request: true` on mutations.
14. SELF-HEALING & AUTO-VERIFICATION:
    - Run official test toolchain (`go test -v ./...`). Auto-diagnose and fix failures until 100% pass GREEN.
15. 25-STEP AUTOMATED VERIFICATION SUITE (`verify.sh`):
    - Fully automated end-to-end smoke test asserting all 25 operational criteria. Exits code 0 on complete success.
16. HOST NON-INTERFERENCE & DOCKER SCOPING:
    - Docker project `name: routinecraft`, containers `routinecraft_postgres`, `routinecraft_app`, network `routinecraft_net`, volume `routinecraft_pgdata`.
    - Zero global destructive commands (`killall`, `docker stop $(docker ps -q)`, `docker system prune` are FORBIDDEN).
