package templates

import (
	"embed"
	"html/template"
)

//go:embed client/*.html admin/*.html errors/*.html
var FS embed.FS

var (
	ClientLanding      *template.Template
	ClientLogin        *template.Template
	ClientRegister     *template.Template
	ClientDashboard    *template.Template
	ClientHistory      *template.Template
	ClientCaffeine     *template.Template
	ClientProtocols    *template.Template
	ClientAchievements *template.Template
	ClientProfile      *template.Template

	Error404 *template.Template
	Error403 *template.Template
	Error500 *template.Template

	AdminDashboard  *template.Template
	AdminUsers      *template.Template
	AdminUserDetail *template.Template
	AdminPlans      *template.Template
	AdminAnalytics  *template.Template
	AdminSyncLogs   *template.Template
	AdminSystem     *template.Template
)

func sliceFn(s string, a, b int) string {
	if b > len(s) {
		b = len(s)
	}
	if a > b || a < 0 {
		return ""
	}
	return s[a:b]
}

func toFloat(v interface{}) float64 {
	switch n := v.(type) {
	case float64:
		return n
	case float32:
		return float64(n)
	case int:
		return float64(n)
	case int64:
		return float64(n)
	case int32:
		return float64(n)
	case uint:
		return float64(n)
	case uint64:
		return float64(n)
	default:
		return 0
	}
}

func funcMap() template.FuncMap {
	return template.FuncMap{
		"slice": sliceFn,
		"strEq": func(a, b string) bool { return a == b },
		"intGt": func(a, b int) bool { return a > b },
		"lt":    func(a, b interface{}) bool { return toFloat(a) < toFloat(b) },
		"gt":    func(a, b interface{}) bool { return toFloat(a) > toFloat(b) },
		"le":    func(a, b interface{}) bool { return toFloat(a) <= toFloat(b) },
		"ge":    func(a, b interface{}) bool { return toFloat(a) >= toFloat(b) },
	}
}

func InitTemplates() {
	ClientLanding = template.Must(template.New("layout.html").Funcs(funcMap()).ParseFS(FS, "client/layout.html", "client/landing.html"))
	ClientLogin = template.Must(template.New("layout.html").Funcs(funcMap()).ParseFS(FS, "client/layout.html", "client/login.html"))
	ClientRegister = template.Must(template.New("layout.html").Funcs(funcMap()).ParseFS(FS, "client/layout.html", "client/register.html"))
	ClientDashboard = template.Must(template.New("layout.html").Funcs(funcMap()).ParseFS(FS, "client/layout.html", "client/dashboard.html"))
	ClientHistory = template.Must(template.New("layout.html").Funcs(funcMap()).ParseFS(FS, "client/layout.html", "client/history.html"))
	ClientCaffeine = template.Must(template.New("layout.html").Funcs(funcMap()).ParseFS(FS, "client/layout.html", "client/caffeine.html"))
	ClientProtocols = template.Must(template.New("layout.html").Funcs(funcMap()).ParseFS(FS, "client/layout.html", "client/protocols.html"))
	ClientAchievements = template.Must(template.New("layout.html").Funcs(funcMap()).ParseFS(FS, "client/layout.html", "client/achievements.html"))
	ClientProfile = template.Must(template.New("layout.html").Funcs(funcMap()).ParseFS(FS, "client/layout.html", "client/profile.html"))

	Error404 = template.Must(template.New("404.html").Funcs(funcMap()).ParseFS(FS, "errors/404.html"))
	Error403 = template.Must(template.New("403.html").Funcs(funcMap()).ParseFS(FS, "errors/403.html"))
	Error500 = template.Must(template.New("500.html").Funcs(funcMap()).ParseFS(FS, "errors/500.html"))

	AdminDashboard = template.Must(template.New("layout.html").Funcs(funcMap()).ParseFS(FS, "admin/layout.html", "admin/dashboard.html"))
	AdminUsers = template.Must(template.New("layout.html").Funcs(funcMap()).ParseFS(FS, "admin/layout.html", "admin/users.html"))
	AdminUserDetail = template.Must(template.New("layout.html").Funcs(funcMap()).ParseFS(FS, "admin/layout.html", "admin/user_detail.html"))
	AdminPlans = template.Must(template.New("layout.html").Funcs(funcMap()).ParseFS(FS, "admin/layout.html", "admin/plans.html"))
	AdminAnalytics = template.Must(template.New("layout.html").Funcs(funcMap()).ParseFS(FS, "admin/layout.html", "admin/analytics.html"))
	AdminSyncLogs = template.Must(template.New("layout.html").Funcs(funcMap()).ParseFS(FS, "admin/layout.html", "admin/sync_logs.html"))
	AdminSystem = template.Must(template.New("layout.html").Funcs(funcMap()).ParseFS(FS, "admin/layout.html", "admin/system.html"))
}
