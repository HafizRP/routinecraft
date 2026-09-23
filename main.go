package main

import (
	"bytes"
	"context"
	"log/slog"
	"net/http"
	"os"
	"os/signal"
	"strings"
	"syscall"
	"time"

	"github.com/go-chi/chi/v5"
	"github.com/go-chi/chi/v5/middleware"

	"routinecraft/internal/auth"
	"routinecraft/internal/database"
	"routinecraft/internal/handlers"
	"routinecraft/internal/templates"
)

func main() {
	slog.SetDefault(slog.New(slog.NewJSONHandler(os.Stdout, nil)))
	dsn := os.Getenv("DATABASE_URL")
	if dsn == "" {
		dsn = "postgres://routinecraft_app:routinecraft_secret_2026@127.0.0.1:5438/routinecraft_db?sslmode=disable"
	}
	if s := os.Getenv("JWT_SECRET"); s != "" {
		auth.JWTSecret = []byte(s)
	}

	ctx := context.Background()
	pool, err := database.InitDB(ctx, dsn)
	if err != nil {
		slog.Error("db init failed", "err", err)
		os.Exit(1)
	}
	defer pool.Close()

	h := handlers.NewHandler(pool)
	r := chi.NewRouter()

	r.Use(middleware.RequestID)
	r.Use(middleware.RealIP)
	r.Use(middleware.Logger)
	r.Use(middleware.Recoverer)
	r.Use(middleware.Timeout(60 * time.Second))
	r.Use(func(next http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			w.Header().Set("X-Content-Type-Options", "nosniff")
			w.Header().Set("X-Frame-Options", "DENY")
			w.Header().Set("X-XSS-Protection", "1; mode=block")
			w.Header().Set("Referrer-Policy", "strict-origin-when-cross-origin")
			w.Header().Set("Content-Security-Policy", "default-src 'self'; script-src 'self' 'unsafe-inline' https://unpkg.com https://cdn.tailwindcss.com; style-src 'self' 'unsafe-inline' https://cdn.jsdelivr.net; img-src 'self' data:; connect-src 'self'; frame-ancestors 'none';")
			next.ServeHTTP(w, r)
		})
	})

	// Public Routes & Probes
	r.Get("/healthz", h.Healthz)
	r.Head("/healthz", h.Healthz)
	r.Get("/readyz", h.Readyz)
	r.Head("/readyz", h.Readyz)
	r.Get("/favicon.ico", h.Favicon)
	r.Get("/", h.RenderLanding)
	r.Get("/login", h.RenderLogin)
	r.Get("/register", h.RenderRegister)
	r.Post("/api/v1/auth/login", h.RateLimit(http.HandlerFunc(h.HandleLogin)).ServeHTTP)
	r.Post("/api/v1/auth/register", h.RateLimit(http.HandlerFunc(h.HandleRegister)).ServeHTTP)
	r.Post("/api/v1/auth/logout", h.HandleLogout)
	r.Get("/api/v1/auth/logout", h.HandleLogout)
	r.Get("/logout", h.HandleLogout)

	// Public preview routes for landing or demo
	r.Get("/dashboard-public", h.RenderDashboard)

	// Protected Client Routes (auth.JWTMiddleware)
	r.Group(func(cr chi.Router) {
		cr.Use(auth.JWTMiddleware)

		cr.Get("/dashboard", h.RenderDashboard)
		cr.Get("/history", h.RenderHistory)
		cr.Get("/caffeine", h.RenderCaffeine)
		cr.Get("/protocols", h.RenderProtocols)
		cr.Get("/achievements", h.RenderAchievements)
		cr.Get("/profile", h.RenderProfile)

		cr.Post("/api/v1/auth/change-password", h.HandleChangePassword)
		cr.Get("/api/v1/user/profile", h.HandleUserProfile)
		cr.Post("/api/v1/user/profile", h.HandleUserProfile)
		cr.Put("/api/v1/user/profile", h.HandleUserProfile)
		cr.Get("/api/v1/user/achievements", h.HandleUserAchievements)

		cr.Post("/api/v1/routine/log", h.HandleRoutineLog)
		cr.Post("/api/v1/routine/preview", h.HandleRoutinePreview)
		cr.Get("/api/v1/routine/history", h.HandleRoutineHistory)
		cr.Delete("/api/v1/routine/{id}", h.HandleRoutineDelete)
		cr.Get("/api/v1/routine/sleep-debt", h.HandleSleepDebt)
		cr.Get("/api/v1/routine/export", h.HandleExport)

		cr.Get("/api/v1/circadian/timeline", h.HandleTimeline)
		cr.Post("/api/v1/caffeine/log", h.HandleCaffeineLog)
		cr.Get("/api/v1/caffeine/status", h.HandleCaffeineStatus)

		cr.Get("/api/v1/recommendations/today", h.HandleRecommendToday)
		cr.Get("/api/v1/recommendations/swap", h.HandleRecommendSwap)
		cr.Post("/api/v1/recommendations/progress", h.HandleProgress)
		cr.Post("/api/v1/recommendations/hydration", h.HandleHydration)
		cr.Post("/api/v1/recommendations/nsdr-complete", h.HandleNSDRComplete)
		cr.Post("/api/v1/recommendations/winddown-complete", h.HandleWinddownComplete)
	})

	// Protected Admin Routes (ADMIN role required)
	r.Group(func(ar chi.Router) {
		ar.Use(auth.JWTMiddleware)
		ar.Use(auth.RoleMiddleware("ADMIN"))

		ar.Get("/admin", h.RenderAdmin)
		ar.Get("/admin/plans", h.RenderAdminPlans)
		ar.Post("/admin/plans/{id}/override", h.HandlePlanOverride)
		ar.Get("/admin/users", h.RenderAdminUsers)
		ar.Get("/admin/users/{id}", h.RenderAdminUserDetail)
		ar.Post("/admin/users/{id}/toggle-status", h.HandleUserToggle)
		ar.Get("/admin/analytics", h.RenderAdminAnalytics)
		ar.Get("/admin/sync-logs", h.RenderAdminSyncLogs)
		ar.Post("/admin/sync/trigger", h.HandleSyncTrigger)
		ar.Get("/admin/system", h.RenderAdminSystem)
		ar.Post("/admin/system/backup", h.HandleAdminSystemBackup)
		ar.Get("/admin/system/backup/download/{file}", h.HandleAdminSystemBackupDownload)

		ar.Get("/api/v1/admin/stats", h.HandleAdminStats)
		ar.Get("/api/v1/admin/users", h.HandleAdminUsersAPI)
		ar.Get("/api/v1/admin/users/{id}", h.HandleAdminUserDetailAPI)
		ar.Get("/api/v1/admin/plans", h.HandleAdminPlansAPI)
		ar.Get("/api/v1/admin/sync-logs", h.HandleAdminSyncLogsAPI)
		ar.Get("/api/v1/admin/export", h.HandleAdminExport)
	})

	// Custom 404 Handler
	r.NotFound(func(w http.ResponseWriter, r *http.Request) {
		if strings.HasPrefix(r.URL.Path, "/api/") {
			w.Header().Set("Content-Type", "application/json")
			w.WriteHeader(http.StatusNotFound)
			w.Write([]byte(`{"error":"not found"}`))
			return
		}
		w.Header().Set("Content-Type", "text/html; charset=utf-8")
		w.WriteHeader(http.StatusNotFound)
		var buf bytes.Buffer
		if err := templates.Error404.ExecuteTemplate(&buf, "404.html", nil); err == nil {
			buf.WriteTo(w)
		} else {
			templates.Error404.Execute(w, nil)
		}
	})

	port := os.Getenv("PORT")
	if port == "" {
		port = os.Getenv("APP_PORT")
	}
	if port == "" {
		port = "8080"
	}

	srv := &http.Server{Addr: ":" + port, Handler: r}
	go func() {
		slog.Info("Starting server", "port", port)
		if err := srv.ListenAndServe(); err != nil && err != http.ErrServerClosed {
			slog.Error("listen failed", "err", err)
		}
	}()

	quit := make(chan os.Signal, 1)
	signal.Notify(quit, syscall.SIGINT, syscall.SIGTERM)
	<-quit
	slog.Info("Shutting down")
	ctxDown, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	srv.Shutdown(ctxDown)
	slog.Info("Exited")
}
