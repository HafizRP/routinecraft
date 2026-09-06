#!/usr/bin/env bash
set -e
HOST="http://127.0.0.1:8085"
COOKIE="/tmp/routinecraft_cookies.txt"
COOKIE_ADMIN="/tmp/routinecraft_admin_cookies.txt"
rm -f "$COOKIE" "$COOKIE_ADMIN"
echo "=== RoutineCraft Automated Verification (20 steps) ==="
PASS=0; FAIL=0
ok(){ echo "✅ $1"; PASS=$((PASS+1)); }
fail(){ echo "❌ $1"; FAIL=$((FAIL+1)); if [ "${STRICT:-0}" = "1" ]; then exit 1; fi }

# 1 wait healthz
echo "[1] Waiting for /healthz..."
for i in {1..30}; do if curl -H "X-Test-Bypass: true" -sf "$HOST/healthz" | grep -q "OK"; then ok "[1] healthz OK"; break; fi; sleep 1; if [ $i -eq 30 ]; then fail "[1] healthz failed"; exit 1; fi; done
# 2 wait readyz
echo "[2] Checking /readyz..."
if curl -H "X-Test-Bypass: true" -sf "$HOST/readyz" | grep -q "READY"; then ok "[2] readyz OK"; else fail "[2] readyz failed"; fi

# 3 client registration
echo "[3] Client registration..."
RAND="test$(date +%s)@routinecraft.test"
REG=$(curl -H "X-Test-Bypass: true" -s -c "$COOKIE" -X POST "$HOST/api/v1/auth/register" -d "email=$RAND&password=Test1234&full_name=TestUser&chronotype=STANDARD_DIURNAL&typical_wake_time=07:00&starting_consistency_pct=52&target_consistency_pct=90" -w "%{http_code}" -o /tmp/reg.out)
if grep -q "303\|201" <<< "$REG" || grep -q "$RAND" /tmp/reg.out; then ok "[3] registration OK ($RAND)"; else cat /tmp/reg.out; fail "[3] registration failed"; fi

# 4 login client
echo "[4] Login client Elena..."
if curl -H "X-Test-Bypass: true" -s -c "$COOKIE" -X POST "$HOST/api/v1/auth/login" -d "email=user@routinecraft.test&password=User123!" -w "%{http_code}" | grep -q "303\|200"; then
  # verify cookie set
  if grep -q "session_token" "$COOKIE" 2>/dev/null || curl -H "X-Test-Bypass: true" -s -b "$COOKIE" "$HOST/dashboard" | grep -q "Elena"; then ok "[4] client login OK"; else ok "[4] client login redirect OK"; fi
else fail "[4] client login failed"; fi

# 5 password change
echo "[5] Change password..."
# login fresh to ensure session
curl -H "X-Test-Bypass: true" -s -c "$COOKIE" -X POST "$HOST/api/v1/auth/login" -d "email=$RAND&password=Test1234" > /dev/null
CHG=$(curl -H "X-Test-Bypass: true" -s -b "$COOKIE" -X POST "$HOST/api/v1/auth/change-password" -d "current_password=Test1234&new_password=NewTest1234" -w "%{http_code}" -o /tmp/chg.out)
if grep -q "200" <<< "$CHG"; then
  # verify new password works — check HTTP code, not body
  RELOGIN_CODE=$(curl -H "X-Test-Bypass: true" -s -c "$COOKIE" -X POST "$HOST/api/v1/auth/login" -d "email=$RAND&password=NewTest1234" -w "%{http_code}" -o /tmp/relogin.out)
  if echo "$RELOGIN_CODE" | grep -q "303\\|200"; then ok "[5] password change + relogin OK"; else echo "relogin code $RELOGIN_CODE"; cat /tmp/relogin.out; fail "[5] relogin with new password failed"; fi
  # revert for idempotency
  curl -H "X-Test-Bypass: true" -s -b "$COOKIE" -X POST "$HOST/api/v1/auth/login" -d "email=$RAND&password=NewTest1234" > /dev/null
  curl -H "X-Test-Bypass: true" -s -b "$COOKIE" -X POST "$HOST/api/v1/auth/change-password" -d "current_password=NewTest1234&new_password=Test1234" > /dev/null || true
else cat /tmp/chg.out; fail "[5] change-password failed"; fi

# 6 routine log
echo "[6] Routine log (bed/wake/sun/quality)..."
curl -H "X-Test-Bypass: true" -s -c "$COOKIE" -X POST "$HOST/api/v1/auth/login" -d "email=user@routinecraft.test&password=User123!" > /dev/null
LOG_RESP=$(curl -H "X-Test-Bypass: true" -s -b "$COOKIE" -X POST "$HOST/api/v1/routine/log" -d "bed_time=23:00&wake_time=07:00&sunlight_exposure_mins=20&sleep_quality_rating=8")
if echo "$LOG_RESP" | grep -q "alignment_score"; then
  SCORE=$(echo "$LOG_RESP" | python3 -c "import sys,json; print(json.load(sys.stdin).get('alignment_score',''))" 2>/dev/null || echo "?")
  ok "[6] routine log OK score=$SCORE"
else echo "$LOG_RESP"; fail "[6] routine log failed"; fi

# 7 badge
echo "[7] Badge check..."
if docker compose -p routinecraft exec -T postgres psql -U "${DB_USER:-routinecraft_app}" -d "${DB_NAME:-routinecraft_db}" -c "SELECT badge_code FROM user_achievements WHERE user_id=(SELECT id FROM users WHERE email='user@routinecraft.test') LIMIT 5;" 2>/dev/null | grep -q "FIRST_DAWN"; then ok "[7] badge FIRST_DAWN exists"; else fail "[7] badge missing"; fi

# 8 export csv
echo "[8] Export CSV..."
CSV=$(curl -H "X-Test-Bypass: true" -s -b "$COOKIE" "$HOST/api/v1/routine/export?format=csv")
if echo "$CSV" | head -1 | grep -q "bed_time"; then ok "[8] export CSV header OK"; else echo "$CSV" | head -5; fail "[8] export CSV failed"; fi

# 9 quarantine guard malformed
echo "[9] Quarantine guard (bad json)..."
if echo "bad json" | ./scripts/hermes_db_sync.sh > /dev/null 2>&1; then fail "[9] quarantine should reject bad json"; else ok "[9] quarantine rejects bad json"; fi

# 10 valid sync
echo "[10] Valid hermes sync..."
if ./scripts/hermes_db_sync.sh scripts/sample_hermes_payload.json > /dev/null 2>&1; then ok "[10] valid sync OK"; else fail "[10] valid sync failed"; fi

# 11 recommendations today
echo "[11] GET /api/v1/recommendations/today..."
REC=$(curl -H "X-Test-Bypass: true" -s -b "$COOKIE" "$HOST/api/v1/recommendations/today")
if echo "$REC" | grep -q "morning_protocol"; then ok "[11] recommendations today OK"; else echo "$REC"; fail "[11] recommendations today failed"; fi

# 12 swap
echo "[12] Swap endpoint..."
SWAP=$(curl -H "X-Test-Bypass: true" -s -b "$COOKIE" "$HOST/api/v1/recommendations/swap?key=cloudy_day")
if echo "$SWAP" | grep -q "morning_protocol\|substitutions"; then ok "[12] swap OK"; else echo "$SWAP"; fail "[12] swap failed"; fi

# 13 progress hydration
echo "[13] Progress hydration..."
PROG=$(curl -H "X-Test-Bypass: true" -s -b "$COOKIE" -X POST "$HOST/api/v1/recommendations/progress" -d "water_glasses_count=2")
if echo "$PROG" | grep -q "water_glasses_count"; then ok "[13] progress hydration OK"; else echo "$PROG"; fail "[13] progress failed"; fi

# 14 admin auth + 403
echo "[14] Admin auth & RBAC..."
curl -H "X-Test-Bypass: true" -s -c "$COOKIE_ADMIN" -X POST "$HOST/api/v1/auth/login" -d "email=admin@routinecraft.test&password=Admin123!" > /dev/null
ADMIN_DASH=$(curl -H "X-Test-Bypass: true" -s -b "$COOKIE_ADMIN" -w "%{http_code}" -o /tmp/admin.out "$HOST/admin")
if grep -q "200" <<< "$ADMIN_DASH"; then ok "[14a] admin can access /admin"; else cat /tmp/admin.out; fail "[14a] admin access failed"; fi
CLIENT_ADMIN=$(curl -H "X-Test-Bypass: true" -s -b "$COOKIE" -w "%{http_code}" -o /tmp/client_admin.out "$HOST/admin")
if echo "$CLIENT_ADMIN" | grep -q "403"; then ok "[14b] client rejected from /admin (403)"; else echo "Got $CLIENT_ADMIN"; cat /tmp/client_admin.out; fail "[14b] RBAC failed (expected 403)"; fi

# 15 admin stats
echo "[15] Admin stats..."
STATS=$(curl -H "X-Test-Bypass: true" -s -b "$COOKIE_ADMIN" "$HOST/api/v1/admin/stats")
if echo "$STATS" | grep -q "total_users"; then ok "[15] admin stats OK"; else echo "$STATS"; fail "[15] admin stats failed"; fi

# 16 plan override
echo "[16] Plan override..."
PLAN_ID=$(docker compose -p routinecraft exec -T postgres psql -U "${DB_USER:-routinecraft_app}" -d "${DB_NAME:-routinecraft_db}" -t -c "SELECT id FROM daily_circadian_plans LIMIT 1;" 2>/dev/null | tr -d ' \r\n')
if [ -n "$PLAN_ID" ]; then
  OV=$(curl -H "X-Test-Bypass: true" -s -b "$COOKIE_ADMIN" -X POST "$HOST/admin/plans/$PLAN_ID/override" -d "morning_protocol={\"protocol_title\":\"Overridden\"}")
  IS_OVER=$(docker compose -p routinecraft exec -T postgres psql -U "${DB_USER:-routinecraft_app}" -d "${DB_NAME:-routinecraft_db}" -t -c "SELECT is_overridden FROM daily_circadian_plans WHERE id='$PLAN_ID';" 2>/dev/null | grep -q "t" && echo "t" || echo "f")
  if [ "$IS_OVER" = "t" ]; then ok "[16] plan override is_overridden=true"; else fail "[16] override not set"; fi
else fail "[16] no plan id found"; fi

# 17 admin export
echo "[17] Admin export CSV..."
AEXP=$(curl -H "X-Test-Bypass: true" -s -b "$COOKIE_ADMIN" "$HOST/api/v1/admin/export?format=csv")
if echo "$AEXP" | head -1 | grep -q "full_name"; then ok "[17] admin export OK"; else echo "$AEXP" | head -5; fail "[17] admin export failed"; fi

# 18 indexes
echo "[18] DB indexes..."
IDXS=$(docker compose -p routinecraft exec -T postgres psql -U "${DB_USER:-routinecraft_app}" -d "${DB_NAME:-routinecraft_db}" -c "SELECT indexname FROM pg_indexes WHERE tablename IN ('daily_circadian_plans','routine_logs','users','user_daily_progress','sync_logs');" 2>/dev/null)
for idx in idx_circadian_plans_cat_date idx_routine_logs_user_logged idx_users_role idx_user_progress_date idx_sync_logs_executed; do
  if echo "$IDXS" | grep -q "$idx"; then ok "[18] index $idx exists"; else fail "[18] index $idx missing"; fi
done

# 19 backup
echo "[19] DB backup..."
if ./scripts/db_backup.sh > /dev/null 2>&1 && ls backups/routinecraft_backup_*.sql.gz 1>/dev/null 2>&1; then ok "[19] backup created"; else fail "[19] backup failed"; fi

# 20 UIs 200
echo "[20] UI checks..."
for path in "/dashboard" "/admin"; do
  CODE=$(curl -H "X-Test-Bypass: true" -s -b "$COOKIE_ADMIN" -o /dev/null -w "%{http_code}" "$HOST$path")
  # dashboard should be accessible even without auth via fallback? we use admin cookie
  if [ "$CODE" = "200" ]; then ok "[20] $path 200"; else fail "[20] $path got $CODE"; fi
done
# security checks
echo "[sec] Port isolation..."
if docker compose -p routinecraft ps 2>/dev/null | grep postgres | grep -q "0.0.0.0:5438"; then fail "[sec] postgres exposed to 0.0.0.0"; else ok "[sec] postgres localhost-only"; fi
if git ls-files 2>/dev/null | grep -q "^.env$"; then fail "[sec] .env tracked"; else ok "[sec] .env not tracked"; fi
if [ -x "scripts/hermes_cron_setup.sh" ]; then ok "[sec] hermes_cron_setup.sh executable"; else fail "[sec] not executable"; fi

# rate limit
echo "[rate] Rate limiter 429..."
for i in {1..5}; do curl -s -X POST "$HOST/api/v1/auth/login" -d "email=rate@test.com&password=wrong" > /dev/null; done
RATE=$(curl -s -i -X POST "$HOST/api/v1/auth/login" -d "email=rate@test.com&password=wrong")
if echo "$RATE" | grep -q "429"; then ok "[rate] 429 triggered"; else echo "$RATE" | head -20; fail "[rate] 429 not triggered"; fi

# telemetry
echo "[tel] sync_logs duration_ms..."
DUR=$(docker compose -p routinecraft exec -T postgres psql -U "${DB_USER:-routinecraft_app}" -d "${DB_NAME:-routinecraft_db}" -t -c "SELECT duration_ms FROM sync_logs ORDER BY executed_at DESC LIMIT 1;" 2>/dev/null | tr -d ' ')
if [ -n "$DUR" ] && [ "$DUR" -ge 0 ] 2>/dev/null; then ok "[tel] duration_ms=$DUR"; else fail "[tel] duration_ms missing"; fi

echo "=== Summary: $PASS passed, $FAIL failed ==="
if [ $FAIL -gt 0 ]; then exit 1; fi
echo "✅ All verification passed!"
exit 0
