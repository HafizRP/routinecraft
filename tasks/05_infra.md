# TASK SPECIFICATION: 05_infra (sre-agent)
# ROLE: Site Reliability Engineer & Container Security Specialist
# TARGET BRANCH: infra/docker-security
# DEPENDENCIES: [04_reviewer]
# MODEL TIER: fast-eval

## 1. OBJECTIVE
Containerize RoutineCraft using a hardened multi-stage Dockerfile and a namespaced Docker Compose configuration with strict host port isolation and non-root runner security.

---

## 2. MULTI-STAGE HARDENED DOCKERFILE (`Dockerfile`)

### 2.1 Stage 1: Build Environment (`golang:1.22-alpine`)
- Installs `ca-certificates`, `git`, `tzdata`.
- Sets working directory to `/build`.
- Copies `go.mod` and `go.sum` first to optimize layer caching (`go mod download`).
- Copies full source tree (`migrations/`, `internal/`, `main.go`).
- Compiles statically linked binary with CGO disabled and stripped debug symbols:
  ```dockerfile
  ENV CGO_ENABLED=0 GOOS=linux
  RUN go build -ldflags="-s -w" -o /build/routinecraft .
  ```

### 2.2 Stage 2: Runtime Environment (`alpine:3.19`)
- Installs essential runtime tools: `ca-certificates`, `tzdata`, `curl`, `postgresql-client`, `gzip`, `jq`, `bash`.
- Creates unprivileged system user and group:
  ```dockerfile
  RUN addgroup -g 10001 appgroup &&       adduser -u 10001 -G appgroup -s /bin/sh -D appuser
  ```
- Creates directories: `/app`, `/app/backups`, `/app/scripts`.
- Copies compiled binary from builder stage to `/app/routinecraft`.
- Copies operational scripts (`scripts/*.sh`) into `/app/scripts/` and sets permissions `chmod +x`.
- Sets recursive ownership to `appuser:appgroup`.
- Switches to non-root execution: `USER appuser`.
- Sets working directory to `/app`.
- Exposes internal application port `8080`.
- Defines container healthcheck probe:
  ```dockerfile
  HEALTHCHECK --interval=10s --timeout=3s --retries=3     CMD curl -f http://127.0.0.1:8080/healthz || exit 1
  ```
- Sets entrypoint: `ENTRYPOINT ["/app/routinecraft"]`.

---

## 3. NAMESPACED DOCKER COMPOSE CONFIGURATION (`docker-compose.yml`)

### 3.1 Project Definition & Service Scoping
```yaml
name: routinecraft

services:
  postgres:
    image: postgres:16-alpine
    container_name: routinecraft_postgres
    restart: unless-stopped
    environment:
      POSTGRES_USER: ${DB_USER:-routinecraft}
      POSTGRES_PASSWORD: ${DB_PASSWORD:-routinecraft_dev_secret}
      POSTGRES_DB: ${DB_NAME:-routinecraft_db}
    ports:
      # STRICT LOCALHOST BINDING - NEVER EXPOSE PUBLICLY OR USE DEFAULT 5432
      - "127.0.0.1:${DB_PORT:-5438}:5432"
    volumes:
      - routinecraft_pgdata:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U $$POSTGRES_USER -d $$POSTGRES_DB"]
      interval: 5s
      timeout: 3s
      retries: 5
    networks:
      - routinecraft_net

  app:
    build:
      context: .
      dockerfile: Dockerfile
    container_name: routinecraft_app
    restart: unless-stopped
    ports:
      # SAFE APP PORT BINDING - AVOIDS HOST DEFAULT 8080
      - "${APP_PORT:-8085}:8080"
    environment:
      - APP_PORT=8080
      - DB_HOST=postgres
      - DB_PORT=5432
      - DB_USER=${DB_USER:-routinecraft}
      - DB_PASSWORD=${DB_PASSWORD:-routinecraft_dev_secret}
      - DB_NAME=${DB_NAME:-routinecraft_db}
      - DB_SSLMODE=disable
      - JWT_SECRET=${JWT_SECRET:-routinecraft_insecure_jwt_secret_dev_only}
      - SESSION_SECRET=${SESSION_SECRET:-routinecraft_insecure_session_secret_dev_only}
      - ENVIRONMENT=production
    depends_on:
      postgres:
        condition: service_healthy
    healthcheck:
      test: ["CMD", "curl", "-f", "http://127.0.0.1:8080/healthz"]
      interval: 10s
      timeout: 5s
      retries: 3
    stop_grace_period: 15s
    networks:
      - routinecraft_net

networks:
  routinecraft_net:
    name: routinecraft_net
    driver: bridge

volumes:
  routinecraft_pgdata:
    name: routinecraft_pgdata
```

---

## 4. DOCKER CONTEXT HYGIENE (`.dockerignore`)
Must exclude:
```
.git
.gitignore
.hermesignore
node_modules
backups/
*.sql.gz
.env
*.pem
*.key
state/logs/
tmp/
```

---

## 5. OBSERVABILITY & HEALTH PROBES
- `/healthz`: Liveness probe returning `HTTP 200 OK` (JSON: `{"status": "healthy"}`).
- `/readyz`: Readiness probe verifying PostgreSQL connection via `pgxpool.Ping(ctx)`. Returns `HTTP 200 OK` (JSON: `{"status": "ready", "database": "connected"}`) or `HTTP 503 Service Unavailable`.

---

## 6. OWNED FILES & BOUNDARIES
- **Owned**: `Dockerfile`, `docker-compose.yml`, `.dockerignore`
- **Forbidden**: `internal/service/*`, `internal/handlers/*`, `scripts/*`

## 7. EXIT PROTOCOL
Output valid JSON adhering to `contracts/task_output.schema.json`.
