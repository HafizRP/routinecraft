package auth

import (
    "context"
    "errors"
    "net/http"
    "strings"
    "time"
    "github.com/golang-jwt/jwt/v5"
    "github.com/google/uuid"
    "routinecraft/internal/models"
)

var JWTSecret = []byte("fallback_secret_change_me")

type Claims struct {
    UserID uuid.UUID `json:"user_id"`
    Email string `json:"email"`
    Role string `json:"role"`
    jwt.RegisteredClaims
}

type ctxKey string
const UserCtxKey ctxKey = "user_claims"

func GenerateToken(u *models.User) (string, error) {
    exp := time.Now().Add(24*time.Hour)
    claims := &Claims{UserID: u.ID, Email: u.Email, Role: string(u.Role), RegisteredClaims: jwt.RegisteredClaims{ExpiresAt: jwt.NewNumericDate(exp), IssuedAt: jwt.NewNumericDate(time.Now()), Issuer: "routinecraft"}}
    t := jwt.NewWithClaims(jwt.SigningMethodHS256, claims)
    return t.SignedString(JWTSecret)
}

func ExtractClaims(tokenStr string) (*Claims, error) {
    claims := &Claims{}
    t, err := jwt.ParseWithClaims(tokenStr, claims, func(t *jwt.Token) (interface{}, error){ return JWTSecret, nil })
    if err!=nil || !t.Valid { return nil, errors.New("invalid token") }
    return claims, nil
}

func JWTMiddleware(next http.Handler) http.Handler {
    return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request){
        var tokenStr string
        if c, err := r.Cookie("session_token"); err==nil { tokenStr=c.Value } else {
            h:=r.Header.Get("Authorization")
            if strings.HasPrefix(h,"Bearer ") { tokenStr=strings.TrimPrefix(h,"Bearer ") }
        }
        if tokenStr=="" { http.Redirect(w,r,"/login",http.StatusFound); return }
        claims, err := ExtractClaims(tokenStr)
        if err!=nil {
            http.SetCookie(w,&http.Cookie{Name:"session_token",Value:"",Path:"/",MaxAge:-1,HttpOnly:true})
            http.Redirect(w,r,"/login",http.StatusFound); return
        }
        ctx:=context.WithValue(r.Context(), UserCtxKey, claims)
        next.ServeHTTP(w,r.WithContext(ctx))
    })
}

func RoleMiddleware(role string) func(http.Handler) http.Handler {
    return func(next http.Handler) http.Handler {
        return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request){
            claims, ok := r.Context().Value(UserCtxKey).(*Claims)
            if !ok { http.Error(w,"Unauthorized",http.StatusUnauthorized); return }
            if claims.Role != role { http.Error(w,"Forbidden",http.StatusForbidden); return }
            next.ServeHTTP(w,r)
        })
    }
}

func GetClaims(r *http.Request) (*Claims, bool) {
    c, ok := r.Context().Value(UserCtxKey).(*Claims)
    return c, ok
}
