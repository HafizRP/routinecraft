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
	AlignmentScore       float64   `json:"alignment_score"`
	AlignmentCategory    string    `json:"alignment_category"`
	Notes                *string   `json:"notes"`
	LoggedAt             time.Time `json:"logged_at"`
}

type DailyCircadianPlan struct {
	ID              uuid.UUID `json:"id"`
	PlanDate        time.Time `json:"plan_date"`
	Chronotype     string    `json:"chronotype"`
	MorningProtocol map[string]interface{} `json:"morning_protocol"`
	CaffeineWindow  map[string]interface{} `json:"caffeine_window"`
	EveningWinddown map[string]interface{} `json:"evening_winddown"`
	Substitutions   map[string]interface{} `json:"substitutions"`
	SourceSummary   *string   `json:"source_summary"`
	IsOverridden    bool      `json:"is_overridden"`
	CreatedAt       time.Time `json:"created_at"`
	UpdatedAt       time.Time `json:"updated_at"`
}

type UserDailyProgress struct {
	ID                        uuid.UUID `json:"id"`
	UserID                    uuid.UUID `json:"user_id"`
	PlanID                    *uuid.UUID `json:"plan_id"`
	ProgressDate              time.Time `json:"progress_date"`
	ProtocolsCompleted        []string  `json:"protocols_completed"`
	EveningWinddownCompleted  bool      `json:"evening_winddown_completed"`
	WaterGlassesCount         int       `json:"water_glasses_count"`
	WaterIntakeLiters         float64   `json:"water_intake_liters"`
	CreatedAt                 time.Time `json:"created_at"`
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
	ID               uuid.UUID `json:"id"`
	SyncDate         time.Time `json:"sync_date"`
	Status           string    `json:"status"`
	TriggerType      string    `json:"trigger_type"`
	CategoriesCount  int       `json:"categories_count"`
	DurationMs       int       `json:"duration_ms"`
	Details          *string   `json:"details"`
	ExecutedAt       time.Time `json:"executed_at"`
}

type RegisterRequest struct {
	Email                  string  `json:"email"`
	Password               string  `json:"password"`
	FullName               string  `json:"full_name"`
	Chronotype             string  `json:"chronotype"`
	TypicalWakeTime        string  `json:"typical_wake_time"`
	StartingConsistencyPct float64 `json:"starting_consistency_pct"`
	TargetConsistencyPct   float64 `json:"target_consistency_pct"`
}

type LoginRequest struct {
	Email    string `json:"email"`
	Password string `json:"password"`
}
