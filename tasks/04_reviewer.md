# TASK SPECIFICATION: 04_reviewer (staff-reviewer)
# ROLE: Staff Engineer Code Reviewer, Security Auditor & Quality Gatekeeper
# TARGET BRANCH: main
# DEPENDENCIES: [01_backend, 02_worker, 03_frontend]
# MODEL TIER: fast-eval

## 1. OBJECTIVE
Conduct a comprehensive staff-level engineering audit, OWASP security evaluation, and mathematical fidelity review of all implementations produced by prior builder agents.

---

## 2. EXHAUSTIVE 25-POINT AUDIT CHECKLIST

### 2.1 Security & RBAC Guardrails
1. **RBAC Isolation**: Confirm that all `/admin/*` and `/api/v1/admin/*` endpoints strictly reject requests from clients with role `CLIENT` by returning `HTTP 403 Forbidden`.
2. **Password Cryptography**: Verify password hashing uses `golang.org/x/crypto/bcrypt` with cost factor 12 and constant-time password comparisons.
3. **Rate Limiting**: Confirm rate limiting middleware is applied to `/api/v1/auth/login` and `/api/v1/auth/change-password` (max 5 req/min/IP), triggering `HTTP 429 Too Many Requests` on the 6th attempt with header `Retry-After: 60`.
4. **Secret Isolation**: Ensure zero plaintext secrets, database passwords, or JWT secrets exist in source code, scripts, or commit history. Verify `.env` is absent from git tracking.
5. **Security Headers**: Verify HTTP response headers include `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `X-XSS-Protection: 1; mode=block`, and Content Security Policy (CSP).
6. **Session & Cookie Hygiene**: Verify cookies use `HttpOnly`, `SameSite=Lax`, and `Path=/`.
7. **Input Validation**: Ensure strict range checks on all biometrics (Sleep: 1.0-18.0h, Sunlight: 0-240m, Quality: 1-10, Caffeine: 0-1000mg).

### 2.2 Hermes Sync & Quarantine Integrity
8. **JSON Schema Quarantine**: Confirm `scripts/hermes_db_sync.sh` validates incoming payloads with `jq` (syntax, exactly 5 chronotypes, mandatory keys) BEFORE modifying PostgreSQL.
9. **Failure Handling**: Assert that malformed JSON triggers return code `1`, logs `status='FAILED'` in `sync_logs`, and preserves existing table rows without alteration.
10. **Parameterized Queries**: Confirm all database mutations use parameterized SQL queries (`$1, $2, ...`) with zero string concatenation.
11. **Telemetry Accuracy**: Confirm `duration_ms` is measured and stored in `sync_logs`.
12. **Retention Policy**: Verify `scripts/db_backup.sh` enforces the 7-day retention cleanup.

### 2.3 Mathematical & Biological Domain Fidelity
13. **CAI Scoring Formula**: Confirm Circadian Alignment Index accurately sums all 5 subscores (Duration 35pt, Lux 25pt, Regularity 20pt, Quality 10pt, Caffeine Cutoff 10pt) into 0-100 scale.
14. **Caffeine Kinetics**: Verify decay formula $C(t) = C_0 	imes 0.5^{(\Delta t / 5.5)}$ and bedtime safety categorization (<25mg, 25-50mg, >50mg).
15. **Streak State Machine**: Verify same-day idempotent logging, consecutive-day increment, and skipped-day reset to 1.
16. **Anti-Blank Card Fallback**: Confirm query fallback `WHERE chronotype = $1 AND plan_date <= CURRENT_DATE ORDER BY plan_date DESC LIMIT 1` is used.
17. **12 Milestone Badges**: Verify automated unlocking logic across all 12 badges.

### 2.4 Code Quality & Zero-Placeholder Policy
18. **Zero Placeholders**: Search for `TODO`, `FIXME`, empty stubs, mock handlers, or placeholder templates across all files. Zero tolerance.
19. **Complete Client Views (C1-C8)**: Ensure all 8 client templates are fully authored with real markup and HTMX attributes.
20. **Complete Admin Views (A1-A7)**: Ensure all 7 admin templates are fully authored with real tables, charts, and forms.
21. **Reusable Components**: Verify all 11 UI partials in `internal/templates/components/` exist and render properly.
22. **Clean Error Handling**: Check that database connection drops and query errors return appropriate HTTP error codes and render circadian error views.

### 2.5 Test Suite Execution
23. **Unit Tests**: Run `go test -v ./...` in the terminal. All unit tests must pass with 100% GREEN exit code 0.
24. **Build Compilation**: Run `go build -v ./...` to ensure zero compilation or linker errors.
25. **Schema Migration Validation**: Confirm migration files syntax is valid PostgreSQL DDL.

---

## 3. REVIEW EXECUTION & MERGE PROTOCOL
- **If Defects Found**:
  - Output verdict `"REJECT"`.
  - Provide structured, actionable directives in `feedback_notes`.
  - The orchestrator will roll back the workspace (`git checkout -- .`) and re-dispatch the responsible builder agent.
- **If All 25 Checks Satisfied**:
  - Output verdict `"PASS"`.
  - In Cloud Mode: Approve PRs (`gh pr review <PR> --approve`) and squash-merge (`gh pr merge <PR> --squash --delete-branch`). Sync `main`.
  - In Local Mode: Squash-merge feature branches into `main`:
    ```bash
    git checkout main
    git merge --squash feat/backend-core
    git commit -m "feat(backend): complete core architecture, migrations, and services"
    git merge --squash feat/hermes-cron-db-sync
    git commit -m "feat(worker): hermes cron, sync script, and backup utility"
    git merge --squash feat/client-backoffice-ui
    git commit -m "feat(frontend): client portal and admin backoffice views"
    ```
  - Emit JSON satisfying `contracts/task_output.schema.json`.

---

## 4. FILES YOU MAY MODIFY
`main` branch integration fixes only (committed with `fix:` prefix).

## 5. EXIT PROTOCOL
Output valid JSON adhering to `contracts/task_output.schema.json`.
