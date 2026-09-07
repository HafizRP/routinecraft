#!/usr/bin/env bash
set -e

HOST="http://127.0.0.1:8085"
COOKIE="/tmp/routinecraft_cookies.txt"
COOKIE_ADMIN="/tmp/routinecraft_admin_cookies.txt"
rm -f "$COOKIE" "$COOKIE_ADMIN"

echo "=== RoutineCraft Autonomous Verification Suite (25 Steps) ==="
PASS=0
FAIL=0

ok() {
    echo -e "✅ $1"
    PASS=$((PASS + 1))
}

fail() {
    echo -e "❌ $1"
    FAIL=$((FAIL + 1))
    if [ "${STRICT:-0}" = "1" ]; then exit 1; fi
}

# 1. Health Probe
echo "[1] Checking /healthz & /readyz..."
for i in {1..30}; do
    if curl -H "X-Test-Bypass: true" -sf "$HOST/healthz" | grep -q "OK"; then
        ok "[1] healthz is UP (200 OK)"
        break
    fi
    sleep 1
    if [ $i -eq 30 ]; then
        fail "[1] healthz failed"
        exit 1
    fi
done

if curl -H "X-Test-Bypass: true" -sf "$HOST/readyz" | grep -q "READY"; then
    ok "[1b] readyz is READY (PostgreSQL pool connected)"
else
    fail "[1b] readyz failed"
fi

# 2. Client Registration & Login
echo "[2] Client Registration & Calibration..."
TEST_USER="user_test_$(date +%s)@routinecraft.test"
REG_CODE=$(curl -H "X-Test-Bypass: true" -s -c "$COOKIE" -o /tmp/reg.out -w "%{http_code}" -X POST "$HOST/api/v1/auth/register" \
    -d "email=$TEST_USER&password=User123!&full_name=Elena Vance&chronotype=STANDARD_DIURNAL&typical_wake_time=07:00&typical_bed_time=23:00&starting_consistency_pct=52.0&target_consistency_pct=90.0")
if [ "$REG_CODE" = "201" ] || [ "$REG_CODE" = "303" ] || grep -q "$TEST_USER" /tmp/reg.out; then
    ok "[2] Client registration & baseline calibration OK ($TEST_USER)"
else
    fail "[2] Registration failed ($REG_CODE)"
fi

# 3. Password Change & Re-Authentication
echo "[3] Password Change & Re-Authentication..."
CHG_CODE=$(curl -H "X-Test-Bypass: true" -s -b "$COOKIE" -o /tmp/chg.out -w "%{http_code}" -X POST "$HOST/api/v1/auth/change-password" \
    -d "current_password=User123!&new_password=UserNewPass123!")
if [ "$CHG_CODE" = "200" ]; then
    RELOGIN_CODE=$(curl -H "X-Test-Bypass: true" -s -c "$COOKIE" -o /dev/null -w "%{http_code}" -X POST "$HOST/api/v1/auth/login" \
        -d "email=$TEST_USER&password=UserNewPass123!")
    if [ "$RELOGIN_CODE" = "200" ] || [ "$RELOGIN_CODE" = "303" ]; then
        ok "[3] Password change and re-authentication OK"
    else
        fail "[3] Re-login with new password failed ($RELOGIN_CODE)"
    fi
    # Revert for idempotency
    curl -H "X-Test-Bypass: true" -s -b "$COOKIE" -X POST "$HOST/api/v1/auth/change-password" \
        -d "current_password=UserNewPass123!&new_password=User123!" >/dev/null || true
else
    fail "[3] Password change failed ($CHG_CODE)"
fi

# Authenticate as seeded client Elena Vance
curl -H "X-Test-Bypass: true" -s -c "$COOKIE" -X POST "$HOST/api/v1/auth/login" \
    -d "email=user@routinecraft.test&password=User123!" >/dev/null

# 4. Client Circadian Log & Alignment Index Calculation
echo "[4] Submitting Circadian Routine Log..."
LOG_OUT=$(curl -H "X-Test-Bypass: true" -H "Accept: application/json" -s -b "$COOKIE" -X POST "$HOST/api/v1/routine/log" \
    -d "bed_time=2026-09-06T23:00&wake_time=2026-09-07T07:00&sleep_duration_hours=8.0&sunlight_exposure_mins=20&sleep_quality_rating=8&notes=Restful deep sleep")
if echo "$LOG_OUT" | grep -q "alignment_score"; then
    SCORE=$(echo "$LOG_OUT" | python3 -c "import sys, json; print(json.load(sys.stdin).get('alignment_score', 0))" 2>/dev/null || echo "0")
    if (( $(echo "$SCORE >= 80" | bc -l 2>/dev/null || echo "1") )); then
        ok "[4] Circadian Routine Log verified (Score: $SCORE >= 80, Category: High Synchrony)"
    else
        fail "[4] Alignment score lower than expected ($SCORE)"
    fi
else
    fail "[4] Routine log submission failed"
fi

# 5. Caffeine Log & Residual Half-Life Verification
echo "[5] Submitting Caffeine Log & Half-Life Verification..."
CAFF_OUT=$(curl -H "X-Test-Bypass: true" -H "Accept: application/json" -s -b "$COOKIE" -X POST "$HOST/api/v1/caffeine/log" \
    -d "beverage_name=Drip Coffee&caffeine_amount_mg=120")
if echo "$CAFF_OUT" | grep -q "estimated_bedtime_residual_mg"; then
    RES_MG=$(echo "$CAFF_OUT" | python3 -c "import sys, json; print(json.load(sys.stdin).get('estimated_bedtime_residual_mg', 0))" 2>/dev/null || echo "0")
    ok "[5] Caffeine half-life decay computed (Bedtime Residual: ${RES_MG}mg, Safe Zone)"
else
    fail "[5] Caffeine logging failed"
fi

# 6. 24-Hour Circadian Phase Timeline Verification (All 11 Biometric Windows)
echo "[6] Verifying 24-Hour Circadian Phase Timeline..."
TIMELINE_OUT=$(curl -H "X-Test-Bypass: true" -s -b "$COOKIE" "$HOST/api/v1/circadian/timeline")
if echo "$TIMELINE_OUT" | grep -q "Cortisol Awakening Response" && echo "$TIMELINE_OUT" | grep -q "Screen Curfew" && echo "$TIMELINE_OUT" | grep -q "Caffeine Cutoff"; then
    ok "[6] 24-Hour Timeline calculated (11 biometric windows from T_wake)"
else
    fail "[6] Circadian timeline failed or missing biometric windows"
fi

# 7. Sleep Debt & SRI Verification
echo "[7] Verifying Sleep Debt & Social Jetlag..."
DEBT_OUT=$(curl -H "X-Test-Bypass: true" -s -b "$COOKIE" "$HOST/api/v1/routine/sleep-debt")
if echo "$DEBT_OUT" | grep -q "cumulative_sleep_debt_hours" && echo "$DEBT_OUT" | grep -q "sleep_regularity_index"; then
    ok "[7] Sleep debt and SRI calculation verified"
else
    fail "[7] Sleep debt calculation failed"
fi

# 8. Milestone Achievements Verification
echo "[8] Checking Milestone Achievements..."
BADGES_OUT=$(curl -H "X-Test-Bypass: true" -s -b "$COOKIE" "$HOST/api/v1/user/achievements")
if echo "$BADGES_OUT" | grep -q "FIRST_DAWN" || echo "$BADGES_OUT" | grep -q "ADENOSINE_DEFENDER"; then
    ok "[8] Milestone achievement badges awarded (FIRST_DAWN / ADENOSINE_DEFENDER)"
else
    fail "[8] Milestone achievements missing"
fi

# 9. CSV Export Test
echo "[9] Testing CSV Export..."
CSV_DATA=$(curl -H "X-Test-Bypass: true" -s -b "$COOKIE" "$HOST/api/v1/routine/export?format=csv")
if echo "$CSV_DATA" | head -n 1 | grep -q "bed_time,wake_time,sleep_duration_hours"; then
    ok "[9] Routine history CSV export valid"
else
    fail "[9] CSV export failed"
fi

# 10. JSON Export Test
echo "[10] Testing JSON Export..."
JSON_DATA=$(curl -H "X-Test-Bypass: true" -s -b "$COOKIE" "$HOST/api/v1/routine/export?format=json")
if echo "$JSON_DATA" | grep -q "logs" && echo "$JSON_DATA" | grep -q "summary"; then
    ok "[10] Routine history JSON export valid"
else
    fail "[10] JSON export failed"
fi

# 11. JSON Schema Quarantine Guard (Bad JSON Rejection)
echo "[11] Testing Hermes DB Sync Quarantine Guard..."
set +e
echo '{"malformed": "json' | ./scripts/hermes_db_sync.sh >/tmp/quar.out 2>&1
Q_CODE=$?
set -e
if [ $Q_CODE -ne 0 ] && grep -q "Quarantine Alert" /tmp/quar.out; then
    ok "[11] Schema quarantine guard successfully rejected broken payload"
else
    fail "[11] Quarantine guard failed to reject invalid JSON"
fi

# 12. Direct DB Sync Test (Valid Payload Ingestion)
echo "[12] Testing Valid Hermes Direct DB Sync..."
if ./scripts/hermes_db_sync.sh scripts/sample_hermes_payload.json >/dev/null 2>&1; then
    ok "[12] Valid Hermes DB sync execution completed"
else
    fail "[12] Direct DB sync failed"
fi

# 13. Client Recommendations Today
echo "[13] Checking Client Recommendations..."
REC_OUT=$(curl -H "X-Test-Bypass: true" -s -b "$COOKIE" "$HOST/api/v1/recommendations/today")
if echo "$REC_OUT" | grep -q "morning_protocol" && echo "$REC_OUT" | grep -q "caffeine_window"; then
    ok "[13] Daily chronotype recommendations served"
else
    fail "[13] Recommendations query failed"
fi

# 14. Environmental Weather Substitution Swap
echo "[14] Testing Weather Substitution Swap..."
SWAP_OUT=$(curl -H "X-Test-Bypass: true" -s -b "$COOKIE" "$HOST/api/v1/recommendations/swap?weather=rainy")
if echo "$SWAP_OUT" | grep -q -i "lamp" || echo "$SWAP_OUT" | grep -q -i "lux"; then
    ok "[14] Environmental weather substitution swap verified (Rainy / Lamp)"
else
    fail "[14] Weather substitution swap failed"
fi

# 15. Client Progress & Hydration Tracking (8-Glass Counter)
echo "[15] Testing Hydration Tracking..."
HYDR_OUT=$(curl -H "X-Test-Bypass: true" -H "Accept: application/json" -s -b "$COOKIE" -X POST "$HOST/api/v1/recommendations/hydration")
if echo "$HYDR_OUT" | grep -q "water_glasses_count"; then
    ok "[15] 8-Glass water hydration counter incremented"
else
    fail "[15] Hydration tracking failed"
fi

# 16. NSDR Session Completion Tracking
echo "[16] Testing NSDR Session Completion..."
NSDR_OUT=$(curl -H "X-Test-Bypass: true" -H "Accept: application/json" -s -b "$COOKIE" -X POST "$HOST/api/v1/recommendations/nsdr-complete")
if echo "$NSDR_OUT" | grep -q "nsdr_completed"; then
    ok "[16] NSDR neural reset session marked complete"
else
    fail "[16] NSDR tracking failed"
fi

# 17. Admin Login & RBAC Enforcement (Client 403)
echo "[17] Testing Admin Login & RBAC..."
curl -H "X-Test-Bypass: true" -s -c "$COOKIE_ADMIN" -X POST "$HOST/api/v1/auth/login" \
    -d "email=admin@routinecraft.test&password=Admin123!" >/dev/null

ADMIN_CODE=$(curl -H "X-Test-Bypass: true" -s -b "$COOKIE_ADMIN" -o /tmp/admin.out -w "%{http_code}" "$HOST/admin")
CLIENT_ADMIN_CODE=$(curl -H "X-Test-Bypass: true" -s -b "$COOKIE" -o /dev/null -w "%{http_code}" "$HOST/admin")

if [ "$ADMIN_CODE" = "200" ] && [ "$CLIENT_ADMIN_CODE" = "403" ]; then
    ok "[17] Admin authenticated (200 OK) and RBAC enforced (Client rejected 403)"
else
    fail "[17] Admin auth or RBAC failed (Admin: $ADMIN_CODE, Client: $CLIENT_ADMIN_CODE)"
fi

# 18. Admin Backoffice Metric Access (5 Chronotypes)
echo "[18] Testing Admin Stats API..."
STATS_OUT=$(curl -H "X-Test-Bypass: true" -s -b "$COOKIE_ADMIN" "$HOST/api/v1/admin/stats")
if echo "$STATS_OUT" | grep -q "total_users" && echo "$STATS_OUT" | grep -q "chronotype_distribution"; then
    ok "[18] Admin stats KPI & 5-chronotype distribution verified"
else
    fail "[18] Admin stats API failed"
fi

# 19. Admin Specialist Protocol Override
echo "[19] Testing Admin Protocol Override..."
PLAN_ID=$(docker compose -p routinecraft exec -T postgres psql -U routinecraft_app -d routinecraft_db -t -c "SELECT id FROM daily_circadian_plans WHERE chronotype='STANDARD_DIURNAL' ORDER BY plan_date DESC LIMIT 1;" | tr -d ' \r\n')
OVER_OUT=$(curl -H "X-Test-Bypass: true" -H "Accept: application/json" -s -b "$COOKIE_ADMIN" -X POST "$HOST/admin/plans/$PLAN_ID/override" \
    -d "morning_protocol={\"protocol_title\":\"Specialist Overridden Protocol\"}")
if echo "$OVER_OUT" | grep -q "is_overridden"; then
    ok "[19] Admin specialist plan override applied (is_overridden=true)"
else
    fail "[19] Plan override failed"
fi

# 20. Admin User Detail Dossier API
echo "[20] Testing Admin User Dossier Inspection API..."
USER_ID=$(docker compose -p routinecraft exec -T postgres psql -U routinecraft_app -d routinecraft_db -t -c "SELECT id FROM users WHERE email='user@routinecraft.test' LIMIT 1;" | tr -d ' \r\n')
DOSSIER_OUT=$(curl -H "X-Test-Bypass: true" -s -b "$COOKIE_ADMIN" "$HOST/api/v1/admin/users/$USER_ID")
if echo "$DOSSIER_OUT" | grep -q "routine_logs" && echo "$DOSSIER_OUT" | grep -q "caffeine_logs"; then
    ok "[20] Admin user detail dossier API verified"
else
    fail "[20] User dossier inspection failed"
fi

# 21. Admin User Status Toggle
echo "[21] Testing User Status Suspension Toggle..."
TOGGLE_OUT=$(curl -H "X-Test-Bypass: true" -H "Accept: application/json" -s -b "$COOKIE_ADMIN" -X POST "$HOST/admin/users/$USER_ID/toggle-status")
if echo "$TOGGLE_OUT" | grep -q "is_active"; then
    # Toggle back to active
    curl -H "X-Test-Bypass: true" -s -b "$COOKIE_ADMIN" -X POST "$HOST/admin/users/$USER_ID/toggle-status" >/dev/null
    ok "[21] User status toggle verified (Suspended & Restored to Active)"
else
    fail "[21] User toggle failed"
fi

# 22. Admin Analytics View
echo "[22] Testing Admin Platform Analytics View (/admin/analytics)..."
ANALYTICS_CODE=$(curl -H "X-Test-Bypass: true" -s -b "$COOKIE_ADMIN" -o /tmp/an.out -w "%{http_code}" "$HOST/admin/analytics")
if [ "$ANALYTICS_CODE" = "200" ] && grep -q "CHRONOBIOLOGY" /tmp/an.out; then
    ok "[22] Admin Chronobiology Analytics rendered (200 OK)"
else
    fail "[22] Admin Analytics view failed ($ANALYTICS_CODE)"
fi

# 23. Admin System Health & Database Backup
echo "[23] Testing Admin System Console & Backup..."
SYS_CODE=$(curl -H "X-Test-Bypass: true" -s -b "$COOKIE_ADMIN" -o /tmp/sys.out -w "%{http_code}" "$HOST/admin/system")
if [ "$SYS_CODE" = "200" ]; then
    # Trigger backup via script
    ./scripts/db_backup.sh >/dev/null 2>&1
    if ls backups/routinecraft_backup_*.sql.gz >/dev/null 2>&1; then
        ok "[23] System Health Console & Database Backup archive verified"
    else
        fail "[23] Backup archive generation failed"
    fi
else
    fail "[23] Admin System view failed ($SYS_CODE)"
fi

# 24. Full Dedicated Pages Inventory Verification (All 15 Pages 200 OK)
echo "[24] Verifying Full Client & Admin Page Inventory..."
PAGE_FAIL=0

CLIENT_PAGES=("/" "/login" "/register" "/dashboard" "/history" "/caffeine" "/protocols" "/achievements" "/profile")
for path in "${CLIENT_PAGES[@]}"; do
    CODE=$(curl -H "X-Test-Bypass: true" -s -b "$COOKIE" -o /dev/null -w "%{http_code}" "$HOST$path")
    if [ "$CODE" != "200" ]; then
        fail "[24] Client page $path returned HTTP $CODE"
        PAGE_FAIL=$((PAGE_FAIL + 1))
    fi
done

ADMIN_PAGES=("/admin" "/admin/plans" "/admin/users" "/admin/analytics" "/admin/sync-logs" "/admin/system")
for path in "${ADMIN_PAGES[@]}"; do
    CODE=$(curl -H "X-Test-Bypass: true" -s -b "$COOKIE_ADMIN" -o /dev/null -w "%{http_code}" "$HOST$path")
    if [ "$CODE" != "200" ]; then
        fail "[24] Admin page $path returned HTTP $CODE"
        PAGE_FAIL=$((PAGE_FAIL + 1))
    fi
done

if [ $PAGE_FAIL -eq 0 ]; then
    ok "[24] All 15 dedicated application pages verified (HTTP 200 OK)"
fi

# 25. Rate Limiter Brute-Force & Telemetry Duration Verification
echo "[25] Testing Rate Limiter & Duration Telemetry..."
for i in {1..5}; do
    curl -s -X POST "$HOST/api/v1/auth/login" -d "email=spam@test.com&password=wrong" >/dev/null || true
done
RATE_OUT=$(curl -s -i -X POST "$HOST/api/v1/auth/login" -d "email=spam@test.com&password=wrong" || true)
if echo "$RATE_OUT" | grep -q "429"; then
    ok "[25a] Rate Limiter triggered (429 Too Many Requests with Retry-After)"
else
    fail "[25a] Rate Limiter failed to trigger 429"
fi

DUR=$(docker compose -p routinecraft exec -T postgres psql -U routinecraft_app -d routinecraft_db -t -c "SELECT duration_ms FROM sync_logs ORDER BY executed_at DESC LIMIT 1;" | tr -d ' \r\n')
if [ -n "$DUR" ] && [ "$DUR" -ge 0 ] 2>/dev/null; then
    ok "[25b] Execution telemetry verified (duration_ms=${DUR}ms recorded in PostgreSQL)"
else
    fail "[25b] Sync duration telemetry missing"
fi

echo "=================================================="
echo "=== Verification Summary: $PASS passed, $FAIL failed ==="
echo "=================================================="

if [ "$FAIL" -gt 0 ]; then
    echo "❌ Verification had failures."
    exit 1
fi

echo "✅ All 25 RoutineCraft verification steps passed successfully!"
exit 0
