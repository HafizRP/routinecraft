package models

import (
	"time"

	"github.com/google/uuid"
)

type Role string

const (
	RoleClient Role = "CLIENT"
	RoleAdmin  Role = "ADMIN"
)

type User struct {
	ID                     uuid.UUID  `json:"id"`
	Email                  string     `json:"email"`
	PasswordHash           string     `json:"-"`
	FullName               string     `json:"full_name"`
	Role                   Role       `json:"role"`
	Chronotype             string     `json:"chronotype"`
	TypicalWakeTime        string     `json:"typical_wake_time"`
	TypicalBedTime         string     `json:"typical_bed_time"`
	StartingConsistencyPct float64    `json:"starting_consistency_pct"`
	TargetConsistencyPct   float64    `json:"target_consistency_pct"`
	HabitsChecklist        []string   `json:"habits_checklist"`
	CurrentStreak          int        `json:"current_streak"`
	MaxStreak              int        `json:"max_streak"`
	LastActivityDate       *time.Time `json:"last_activity_date"`
	IsActive               bool       `json:"is_active"`
	CreatedAt              time.Time  `json:"created_at"`
	UpdatedAt              time.Time  `json:"updated_at"`
}

type RoutineLog struct {
	ID                   uuid.UUID `json:"id"`
	UserID               uuid.UUID `json:"user_id"`
	BedTime              time.Time `json:"bed_time"`
	WakeTime             time.Time `json:"wake_time"`
	SleepDurationHours   float64   `json:"sleep_duration_hours"`
	SunlightExposureMins int       `json:"sunlight_exposure_mins"`
	SleepQualityRating   int       `json:"sleep_quality_rating"`
	EnergyRating         int       `json:"energy_rating"`
	AlignmentScore       float64   `json:"alignment_score"`
	AlignmentCategory    string    `json:"alignment_category"`
	Notes                *string   `json:"notes"`
	LoggedAt             time.Time `json:"logged_at"`
}

type CaffeineLog struct {
	ID                         uuid.UUID `json:"id"`
	UserID                     uuid.UUID `json:"user_id"`
	BeverageName               string    `json:"beverage_name"`
	CaffeineAmountMg           int       `json:"caffeine_amount_mg"`
	ConsumedAt                 time.Time `json:"consumed_at"`
	EstimatedBedtimeResidualMg float64   `json:"estimated_bedtime_residual_mg"`
	CreatedAt                  time.Time `json:"created_at"`
}

type DailyCircadianPlan struct {
	ID              uuid.UUID              `json:"id"`
	PlanDate        time.Time              `json:"plan_date"`
	Chronotype      string                 `json:"chronotype"`
	MorningProtocol map[string]interface{} `json:"morning_protocol"`
	CaffeineWindow  map[string]interface{} `json:"caffeine_window"`
	EveningWinddown map[string]interface{} `json:"evening_winddown"`
	Substitutions   map[string]interface{} `json:"substitutions"`
	SourceSummary   *string                `json:"source_summary"`
	IsOverridden    bool                   `json:"is_overridden"`
	CreatedAt       time.Time              `json:"created_at"`
	UpdatedAt       time.Time              `json:"updated_at"`
}

type UserDailyProgress struct {
	ID                       uuid.UUID  `json:"id"`
	UserID                   uuid.UUID  `json:"user_id"`
	PlanID                   *uuid.UUID `json:"plan_id"`
	ProgressDate             time.Time  `json:"progress_date"`
	ProtocolsCompleted       []string   `json:"protocols_completed"`
	EveningWinddownCompleted bool       `json:"evening_winddown_completed"`
	NSDRCompleted            bool       `json:"nsdr_completed"`
	WaterGlassesCount        int        `json:"water_glasses_count"`
	WaterIntakeLiters        float64    `json:"water_intake_liters"`
	CreatedAt                time.Time  `json:"created_at"`
	UpdatedAt                time.Time  `json:"updated_at"`
}

type UserAchievement struct {
	ID               uuid.UUID `json:"id"`
	UserID           uuid.UUID `json:"user_id"`
	BadgeCode        string    `json:"badge_code"`
	BadgeTitle       string    `json:"badge_title"`
	BadgeDescription *string   `json:"badge_description"`
	BadgeIcon        string    `json:"badge_icon"`
	UnlockedAt       time.Time `json:"unlocked_at"`
}

type SyncLog struct {
	ID              uuid.UUID `json:"id"`
	SyncDate        time.Time `json:"sync_date"`
	Status          string    `json:"status"`
	TriggerType     string    `json:"trigger_type"`
	CategoriesCount int       `json:"categories_count"`
	DurationMs      int       `json:"duration_ms"`
	Details         *string   `json:"details"`
	ExecutedAt      time.Time `json:"executed_at"`
}

type RegisterRequest struct {
	Email                  string  `json:"email"`
	Password               string  `json:"password"`
	FullName               string  `json:"full_name"`
	Chronotype             string  `json:"chronotype"`
	TypicalWakeTime        string  `json:"typical_wake_time"`
	TypicalBedTime         string  `json:"typical_bed_time"`
	StartingConsistencyPct float64 `json:"starting_consistency_pct"`
	TargetConsistencyPct   float64 `json:"target_consistency_pct"`
}

type LoginRequest struct {
	Email    string `json:"email"`
	Password string `json:"password"`
}

type BiometricWindow struct {
	Name        string `json:"name"`
	StartTime   string `json:"start_time"`
	EndTime     string `json:"end_time"`
	Description string `json:"description"`
	Color       string `json:"color"`
	IsActive    bool   `json:"is_active"`
}

type CircadianTimeline struct {
	CurrentTime string            `json:"current_time"`
	ActivePhase string            `json:"active_phase"`
	NextAction  string            `json:"next_action"`
	Windows     []BiometricWindow `json:"windows"`
}

type SleepDebtInfo struct {
	CumulativeSleepDebtHours float64 `json:"cumulative_sleep_debt_hours"`
	SocialJetlagMinutes      float64 `json:"social_jetlag_minutes"`
	SleepRegularityIndex     float64 `json:"sleep_regularity_index"`
	Recommendation           string  `json:"recommendation"`
}

type CaffeineStatus struct {
	TotalTodayMg               int           `json:"total_today_mg"`
	CurrentResidualMg          float64       `json:"current_residual_mg"`
	BedtimeProjectedResidualMg float64       `json:"bedtime_projected_residual_mg"`
	SafetyZone                 string        `json:"safety_zone"` // "GREEN", "AMBER", "RED"
	CutoffTime                 string        `json:"cutoff_time"`
	CutoffRemainingMins        int           `json:"cutoff_remaining_mins"`
	Logs                       []CaffeineLog `json:"logs"`
}

type AdminStats struct {
	TotalUsers               int            `json:"total_users"`
	ActiveUsersToday         int            `json:"active_users_today"`
	AvgAlignmentIndex        float64        `json:"avg_alignment_index"`
	CumulativeSleepDebt      float64        `json:"cumulative_sleep_debt"`
	TotalRoutineLogs         int            `json:"total_routine_logs"`
	OverriddenProtocolsCount int            `json:"overridden_protocols_count"`
	ChronotypeDistribution   map[string]int `json:"chronotype_distribution"`
}

type UserDossier struct {
	User         User              `json:"user"`
	RoutineLogs  []RoutineLog      `json:"routine_logs"`
	CaffeineLogs []CaffeineLog     `json:"caffeine_logs"`
	Achievements []UserAchievement `json:"achievements"`
	SleepDebt    SleepDebtInfo     `json:"sleep_debt"`
}
