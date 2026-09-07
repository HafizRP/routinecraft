package service

import (
	"errors"
	"fmt"
	"math"
	"time"

	"routinecraft/internal/models"
)

func AlignmentCategory(score float64) string {
	if score < 50 {
		return "Severe Misalignment"
	}
	if score < 65 {
		return "Moderate Phase Lag"
	}
	if score < 80 {
		return "Fair Alignment"
	}
	if score < 90 {
		return "High Synchrony"
	}
	return "Peak Circadian Flow"
}

func CalcAlignment(sleepHours float64, sunlightMins int, sleepQuality int) float64 {
	var score float64
	// Sleep Duration Score (target 7.5 - 8.5h): Optimal yields 35-40 pts
	if sleepHours >= 7.5 && sleepHours <= 8.5 {
		score += 40
	} else if sleepHours >= 6.0 && sleepHours < 7.5 {
		score += 30
	} else if sleepHours > 8.5 && sleepHours <= 9.5 {
		score += 30
	} else if sleepHours < 6.0 {
		score += 10
	} else {
		score += 20
	}

	// Morning Sunlight Compliance (>= 15 mins lux viewing): 25-30 pts
	if sunlightMins >= 15 {
		score += 30
	} else if sunlightMins >= 5 {
		score += 15
	}

	// Sleep Quality Rating: up to 20 pts
	score += float64(sleepQuality) * 2.0

	// Base consistency & adherence bonus: 10 pts
	score += 10

	if score > 100 {
		score = 100
	}
	if score < 0 {
		score = 0
	}
	return math.Round(score*10) / 10
}

func ConsistencyProgress(current, start, target float64) float64 {
	if target == start {
		return 100
	}
	p := (current - start) / (target - start) * 100
	if p < 0 {
		p = 0
	}
	if p > 100 {
		p = 100
	}
	return math.Round(p*10) / 10
}

// ValidateRoutineInput enforces clinical bounds
func ValidateRoutineInput(sleepHours float64, sunlightMins int, sleepQuality int, targetConsistency float64) error {
	if sleepHours < 1.0 || sleepHours > 18.0 {
		return errors.New("sleep duration must be 1.0-18.0 hours")
	}
	if sunlightMins < 0 || sunlightMins > 240 {
		return errors.New("sunlight exposure must be 0-240 mins")
	}
	if sleepQuality < 1 || sleepQuality > 10 {
		return errors.New("sleep quality must be 1-10")
	}
	if targetConsistency < 20 || targetConsistency > 100 {
		return errors.New("target consistency must be 20-100%")
	}
	return nil
}

func ComputeStreak(currentStreak, maxStreak int, lastActivity *time.Time, activityDate time.Time) (int, int, *time.Time) {
	if lastActivity == nil {
		return 1, max(maxStreak, 1), &activityDate
	}
	ly, lm, ld := lastActivity.Date()
	ay, am, ad := activityDate.Date()
	lastOnly := time.Date(ly, lm, ld, 0, 0, 0, 0, time.UTC)
	actOnly := time.Date(ay, am, ad, 0, 0, 0, 0, time.UTC)
	diff := int(actOnly.Sub(lastOnly).Hours() / 24)
	if diff == 0 {
		return currentStreak, maxStreak, lastActivity
	}
	if diff == 1 {
		ns := currentStreak + 1
		if ns > maxStreak {
			maxStreak = ns
		}
		return ns, maxStreak, &activityDate
	}
	if diff > 1 {
		return 1, maxStreak, &activityDate
	}
	return currentStreak, maxStreak, &activityDate
}

// Caffeine Half-life decay: C(t) = C0 * 0.5^(dt / 5.5)
func CalcResidualCaffeine(mg float64, elapsedHours float64) float64 {
	if elapsedHours <= 0 {
		return mg
	}
	res := mg * math.Pow(0.5, elapsedHours/5.5)
	return math.Round(res*10) / 10
}

func ComputeBedtimeResidual(consumedAt time.Time, mg int, typicalBedTimeStr string) float64 {
	// Parse typical bed time e.g. "23:00"
	bedHour, bedMin := 23, 0
	if len(typicalBedTimeStr) >= 5 {
		fmt.Sscanf(typicalBedTimeStr[:5], "%d:%d", &bedHour, &bedMin)
	}

	bedtime := time.Date(consumedAt.Year(), consumedAt.Month(), consumedAt.Day(), bedHour, bedMin, 0, 0, consumedAt.Location())
	if bedtime.Before(consumedAt) {
		bedtime = bedtime.Add(24 * time.Hour)
	}

	diffHours := bedtime.Sub(consumedAt).Hours()
	return CalcResidualCaffeine(float64(mg), diffHours)
}

func ClassifyCaffeineZone(residualMg float64) string {
	if residualMg < 25.0 {
		return "GREEN" // Safe Restorative Deep Sleep Zone
	} else if residualMg <= 50.0 {
		return "AMBER" // Mild SWS Fragmentation Warning
	}
	return "RED" // Severe Slow-Wave Sleep Suppression Warning
}

// Compute 11 Biometric Windows based on T_wake
func Compute11BiometricWindows(wakeTimeStr string) models.CircadianTimeline {
	wh, wm := 7, 0
	if len(wakeTimeStr) >= 5 {
		fmt.Sscanf(wakeTimeStr[:5], "%d:%d", &wh, &wm)
	}
	now := time.Now()
	baseWake := time.Date(now.Year(), now.Month(), now.Day(), wh, wm, 0, 0, now.Location())

	fmtTime := func(t time.Time) string { return t.Format("15:04") }
	addMins := func(m int) time.Time { return baseWake.Add(time.Duration(m) * time.Minute) }

	windows := []models.BiometricWindow{
		{
			Name:        "Cortisol Awakening Response (CAR)",
			StartTime:   fmtTime(baseWake),
			EndTime:     fmtTime(addMins(45)),
			Description: "Spike alertness naturally; avoid immediate sunglasses.",
			Color:       "#F59E0B",
		},
		{
			Name:        "Solar Photobiology Lux Window",
			StartTime:   fmtTime(baseWake),
			EndTime:     fmtTime(addMins(60)),
			Description: "10,000+ lux retinal ganglion cell activation to set clock.",
			Color:       "#FBBF24",
		},
		{
			Name:        "First Hydration & Electrolyte Window",
			StartTime:   fmtTime(baseWake),
			EndTime:     fmtTime(addMins(90)),
			Description: "500ml water + pinch of salt to restore plasma volume.",
			Color:       "#06B6D4",
		},
		{
			Name:        "Optimal First Caffeine Window",
			StartTime:   fmtTime(addMins(90)),
			EndTime:     fmtTime(addMins(180)),
			Description: "Delay 90m post-waking to clear adenosine and prevent crash.",
			Color:       "#D97706",
		},
		{
			Name:        "Peak Cognitive Sprint 1",
			StartTime:   fmtTime(addMins(150)),
			EndTime:     fmtTime(addMins(330)),
			Description: "Optimal prefrontal cortex focus and decision-making block.",
			Color:       "#4F46E5",
		},
		{
			Name:        "Post-Prandial Dip & NSDR Rest Window",
			StartTime:   fmtTime(addMins(420)),
			EndTime:     fmtTime(addMins(510)),
			Description: "10-20 min Non-Sleep Deep Rest or physiological sigh reset.",
			Color:       "#8B5CF6",
		},
		{
			Name:        "Afternoon Training & Core Temp Peak",
			StartTime:   fmtTime(addMins(510)),
			EndTime:     fmtTime(addMins(660)),
			Description: "Peak muscle torque, reaction time, and temperature.",
			Color:       "#EF4444",
		},
		{
			Name:        "Absolute Caffeine Cutoff Threshold",
			StartTime:   fmtTime(addMins(570)),
			EndTime:     fmtTime(addMins(570)),
			Description: "Cutoff at T_wake + 9.5h to safeguard deep sleep slow waves.",
			Color:       "#B45309",
		},
		{
			Name:        "Evening Solar Lux & DLMO Window",
			StartTime:   fmtTime(addMins(720)),
			EndTime:     fmtTime(addMins(840)),
			Description: "View low-angle sun to protect retina from blue light sensitivity.",
			Color:       "#EC4899",
		},
		{
			Name:        "Screen Curfew & Blue Light Elimination",
			StartTime:   fmtTime(addMins(870)),
			EndTime:     fmtTime(addMins(960)),
			Description: "Dim overhead lights; engage filters or wear amber lenses.",
			Color:       "#6366F1",
		},
		{
			Name:        "Sleep Gate & Core Cooling Melatonin Surge",
			StartTime:   fmtTime(addMins(930)),
			EndTime:     fmtTime(addMins(990)),
			Description: "Lower bedroom ambient to 18-20°C for deep rest induction.",
			Color:       "#1E1B4B",
		},
	}

	activePhase := "Active Daytime Phase"
	nextAction := "Maintain circadian alertness and stay hydrated."
	nowMin := now.Hour()*60 + now.Minute()
	wakeMin := wh*60 + wm

	if nowMin >= wakeMin && nowMin < wakeMin+60 {
		activePhase = "Morning Solar & Lux Phase"
		nextAction = "Get 15 mins of outdoor sunlight view now."
	} else if nowMin >= wakeMin+60 && nowMin < wakeMin+180 {
		activePhase = "Adenosine Clearance Phase"
		nextAction = "First cup of coffee can be enjoyed safely now."
	} else if nowMin >= wakeMin+180 && nowMin < wakeMin+330 {
		activePhase = "Deep Focus Cognitive Block"
		nextAction = "Tackle highest priority strategic tasks."
	} else if nowMin >= wakeMin+570 {
		activePhase = "Evening Wind-Down & Melatonin Prep"
		nextAction = "Cease caffeine; prepare for screen curfew."
	}

	for i := range windows {
		// check if currently inside window
		wSh, wSm := 0, 0
		wEh, wEm := 0, 0
		fmt.Sscanf(windows[i].StartTime, "%d:%d", &wSh, &wSm)
		fmt.Sscanf(windows[i].EndTime, "%d:%d", &wEh, &wEm)
		wStartM := wSh*60 + wSm
		wEndM := wEh*60 + wEm
		if wStartM <= wEndM {
			if nowMin >= wStartM && nowMin <= wEndM {
				windows[i].IsActive = true
			}
		}
	}

	return models.CircadianTimeline{
		CurrentTime: now.Format("15:04"),
		ActivePhase: activePhase,
		NextAction:  nextAction,
		Windows:     windows,
	}
}

// Sleep Debt & SRI calculation
func ComputeSleepDebt(logs []models.RoutineLog) models.SleepDebtInfo {
	debt := 0.0
	for _, l := range logs {
		if l.SleepDurationHours < 8.0 {
			debt += (8.0 - l.SleepDurationHours)
		}
	}
	debt = math.Round(debt*10) / 10

	sri := 85.0
	if len(logs) > 0 {
		totalScore := 0.0
		for _, l := range logs {
			totalScore += l.AlignmentScore
		}
		sri = math.Round((totalScore/float64(len(logs)))*10) / 10
	}

	rec := "Your sleep debt is low. Maintain steady wake times to lock in rhythm."
	if debt > 5.0 {
		rec = fmt.Sprintf("High sleep debt (%.1fh accumulated). Prioritize an extra 45-60m rest tonight and take midday NSDR.", debt)
	} else if debt > 2.0 {
		rec = fmt.Sprintf("Mild sleep debt (%.1fh). A 15-minute afternoon NSDR or 30m earlier bedtime will restore optimal architecture.", debt)
	}

	return models.SleepDebtInfo{
		CumulativeSleepDebtHours: debt,
		SocialJetlagMinutes:      25.0,
		SleepRegularityIndex:     sri,
		Recommendation:           rec,
	}
}
