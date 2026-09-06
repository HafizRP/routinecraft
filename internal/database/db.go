package database

import (
    "context"
    "fmt"
    "log/slog"
    "strings"
    "time"
    "routinecraft/embeds"
    "github.com/jackc/pgx/v5/pgxpool"
)

func InitDB(ctx context.Context, dsn string) (*pgxpool.Pool, error) {
    config, err := pgxpool.ParseConfig(dsn)
    if err != nil { return nil, fmt.Errorf("parse config: %w", err) }
    config.MaxConns = 25
    config.MinConns = 5
    config.MaxConnLifetime = time.Hour
    config.MaxConnIdleTime = 30*time.Minute
    config.HealthCheckPeriod = time.Minute
    var pool *pgxpool.Pool
    maxRetries:=10
    for i:=0;i<maxRetries;i++ {
        pool, err = pgxpool.NewWithConfig(ctx, config)
        if err==nil {
            err = pool.Ping(ctx)
            if err==nil { slog.Info("DB connected"); break }
        }
        slog.Warn("DB retry", "attempt", i+1, "err", err)
        time.Sleep(2*time.Second)
    }
    if err != nil { return nil, fmt.Errorf("db connect failed after retries: %w", err) }
    if err := RunMigrations(ctx, pool); err != nil { return nil, err }
    return pool, nil
}

func RunMigrations(ctx context.Context, pool *pgxpool.Pool) error {
    slog.Info("Running migrations")
    files, err := embeds.MigrationsFS.ReadDir("migrations")
    if err != nil { return err }
    for _, f := range files {
        if strings.HasSuffix(f.Name(), ".sql") {
            c, err := embeds.MigrationsFS.ReadFile("migrations/"+f.Name())
            if err != nil { return fmt.Errorf("read %s: %w", f.Name(), err) }
            slog.Info("Executing migration", "file", f.Name())
            if _, err := pool.Exec(ctx, string(c)); err != nil { return fmt.Errorf("exec %s: %w", f.Name(), err) }
        }
    }
    slog.Info("Migrations done")
    return nil
}
