package templates

import (
	"embed"
	"html/template"
)

//go:embed client/*.html admin/*.html
var FS embed.FS

var (
	ClientLogin     *template.Template
	ClientDashboard *template.Template
	ClientHistory   *template.Template
	ClientProfile   *template.Template
	AdminDashboard  *template.Template
	AdminUsers      *template.Template
	AdminPlans      *template.Template
	AdminSyncLogs   *template.Template
)

func sliceFn(s string, a, b int) string {
	if b > len(s) { b = len(s) }
	if a > b { return "" }
	return s[a:b]
}
func funcMap() template.FuncMap {
	return template.FuncMap{
		"slice": sliceFn,
		"strEq": func(a,b string) bool { return a==b },
		"intGt": func(a,b int) bool { return a>b },
	}
}
func InitTemplates(){
	ClientLogin = template.Must(template.New("layout.html").Funcs(funcMap()).ParseFS(FS, "client/layout.html", "client/login.html"))
	ClientDashboard = template.Must(template.New("layout.html").Funcs(funcMap()).ParseFS(FS, "client/layout.html", "client/dashboard.html"))
	ClientHistory = template.Must(template.New("layout.html").Funcs(funcMap()).ParseFS(FS, "client/layout.html", "client/history.html"))
	ClientProfile = template.Must(template.New("layout.html").Funcs(funcMap()).ParseFS(FS, "client/layout.html", "client/profile.html"))
	AdminDashboard = template.Must(template.New("layout.html").Funcs(funcMap()).ParseFS(FS, "admin/layout.html", "admin/dashboard.html"))
	AdminUsers = template.Must(template.New("layout.html").Funcs(funcMap()).ParseFS(FS, "admin/layout.html", "admin/users.html"))
	AdminPlans = template.Must(template.New("layout.html").Funcs(funcMap()).ParseFS(FS, "admin/layout.html", "admin/plans.html"))
	AdminSyncLogs = template.Must(template.New("layout.html").Funcs(funcMap()).ParseFS(FS, "admin/layout.html", "admin/sync_logs.html"))
}
