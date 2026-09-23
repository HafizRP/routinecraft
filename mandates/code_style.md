# [ARCHITECTURAL CONVENTIONS & MATHEMATICAL MODELS]

## 1. LAYER DECOUPLING & ARCHITECTURE
- Strictly decouple Handlers (`internal/handlers/`) -> Business Services (`internal/service/`) -> Database/Repository (`internal/database/`).
- Handlers handle HTTP parsing, cookie/session extraction, and template rendering.
- Services implement domain algorithms, business rules, and mathematical formulas.
- Database layer manages connection pools (`pgxpool`), queries, and transactional bounds.

## 2. MATHEMATICAL MODELS & FORMULAS
1. Chrono-Pharmacology Caffeine Half-Life Kinetics:
   - Residual caffeine model: C(t) = C0 * 0.5^(dt / 5.5), where t_1/2 = 5.5 hours.
   - Caffeine Cutoff: T_cutoff = T_bed - 9.5 hours.
   - Bedtime Residual Risk:
     * < 25 mg: Green (Restorative Deep Sleep Zone).
     * 25 - 50 mg: Amber (Mild SWS Fragmentation Warning).
     * > 50 mg: Red (Severe Slow-Wave Sleep Suppression Warning).
2. Circadian Alignment Index (CAI, 0-100):
   - Sleep Duration Score (35 pts): Optimal 7.5 - 8.5 hours. Penalty for < 6.0h.
   - Morning Sunlight Lux (25 pts): >= 15 mins outdoor lux.
   - Schedule Regularity (20 pts): Variance vs typical wake time <= 30 mins.
   - Perceived Sleep Quality (10 pts): Rating 1-10 scaled.
   - Caffeine Cutoff Discipline (10 pts): Zero caffeine past cutoff.
   - Classification: Severe Misalignment (<50), Moderate Phase Lag (50-64), Fair Alignment (65-79), High Synchrony (80-89), Peak Circadian Flow (90-100).
3. 3-State Routine Streak Machine:
   - Daily log increments current streak and updates max streak.
   - Missing 1 day resets streak to 0.

## 3. UNIT TESTING CONVENTIONS
- Write explicit unit tests for every business service and algorithm in `internal/service/*_test.go`.
- Run tests via `go test -v ./...`.
- All tests must pass GREEN before marking tasks complete.
