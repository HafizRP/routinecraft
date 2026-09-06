package service

import (
	"errors"
	"math"
	"time"
)

func AlignmentCategory(score float64) string {
	if score < 50 { return "Severe Misalignment" }
	if score < 65 { return "Moderate Phase Lag" }
	if score < 80 { return "Fair Alignment" }
	if score < 90 { return "High Synchrony" }
	return "Peak Circadian Flow"
}

func CalcAlignment(sleepHours float64, sunlightMins int, sleepQuality int) float64 {
	var score float64
	if sleepHours >= 7.5 && sleepHours <= 8.5 { score += 40
	} else if sleepHours >= 6 && sleepHours < 7.5 { score += 30
	} else if sleepHours > 8.5 && sleepHours <= 9.0 { score += 30
	} else if sleepHours < 6 { score += 10
	} else { score += 20 }
	if sunlightMins >= 15 { score += 30 } else if sunlightMins >= 5 { score += 15 }
	score += float64(sleepQuality) * 2.0
	score += 10
	if score > 100 { score = 100 }
	if score < 0 { score = 0 }
	return math.Round(score*10)/10
}

func ConsistencyProgress(current, start, target float64) float64 {
	if target == start { return 100 }
	p := (current - start) / (target - start) * 100
	if p < 0 { p = 0 }
	if p > 100 { p = 100 }
	return math.Round(p*10)/10
}

// ValidateRoutineInput enforces clinical bounds
func ValidateRoutineInput(sleepHours float64, sunlightMins int, sleepQuality int, targetConsistency float64) error {
	if sleepHours < 1.0 || sleepHours > 18.0 { return errors.New("sleep duration must be 1.0-18.0 hours") }
	if sunlightMins < 0 || sunlightMins > 240 { return errors.New("sunlight exposure must be 0-240 mins") }
	if sleepQuality < 1 || sleepQuality > 10 { return errors.New("sleep quality must be 1-10") }
	if targetConsistency < 20 || targetConsistency > 100 { return errors.New("target consistency must be 20-100%") }
	return nil
}

func ComputeStreak(currentStreak, maxStreak int, lastActivity *time.Time, activityDate time.Time) (int,int,*time.Time) {
	if lastActivity == nil { return 1, max(maxStreak,1), &activityDate }
	ly,lm,ld := lastActivity.Date()
	ay,am,ad := activityDate.Date()
	lastOnly := time.Date(ly,lm,ld,0,0,0,0,time.UTC)
	actOnly := time.Date(ay,am,ad,0,0,0,0,time.UTC)
	diff := int(actOnly.Sub(lastOnly).Hours()/24)
	if diff==0 { return currentStreak, maxStreak, lastActivity }
	if diff==1 { ns:=currentStreak+1; if ns>maxStreak { maxStreak=ns }; return ns,maxStreak,&activityDate }
	if diff>1 { return 1, maxStreak, &activityDate }
	return currentStreak, maxStreak, &activityDate
}

// Circadian windows
type CircadianWindows struct {
	SolarWindow     string
	CaffeineWindow  string
	FlowSprint      string
	CaffeineCutoff  string
	WinddownStart   string
	TargetBedtime   string
}

func ComputeWindows(wakeTime string, bedTime string) CircadianWindows {
	// parse HH:MM, fallback 07:00/23:00
	wt,_ := time.Parse("15:04", wakeTime)
	bt,_ := time.Parse("15:04", bedTime)
	if wt.IsZero() { wt,_ = time.Parse("15:04", "07:00") }
	if bt.IsZero() { bt,_ = time.Parse("15:04", "23:00") }
	fmt := func(t time.Time) string { return t.Format("15:04") }
	return CircadianWindows{
		SolarWindow:    fmt(wt) + " - " + fmt(wt.Add(60*time.Minute)),
		CaffeineWindow: fmt(wt.Add(90*time.Minute)) + " cutoff",
		FlowSprint:     fmt(wt.Add(150*time.Minute)) + " - " + fmt(wt.Add(5*time.Hour)),
		CaffeineCutoff: fmt(wt.Add(570*time.Minute)),
		WinddownStart:  fmt(bt.Add(-60*time.Minute)),
		TargetBedtime:  fmt(bt),
	}
}
