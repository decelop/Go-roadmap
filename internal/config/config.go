package config

import (
	"os"
	"strconv"

	"github.com/joho/godotenv"
)

type Config struct {
	AppPort              string
	AppEnv               string
	DBHost               string
	DBPort               string
	DBUser               string
	DBPassword           string
	DBName               string
	DBSSLMode            string
	JWTSecret            string
	JWTAccessTTLMinutes  int
	JWTRefreshTTLDays    int
	CodeTimeoutSeconds   int
	CodeMemoryLimitMB    int
}

func Load() (*Config, error) {
	// Пытаемся загрузить .env (игнорируем ошибку, если файла нет)
	_ = godotenv.Load()
	_ = godotenv.Load("configs/.env")
	_ = godotenv.Load("configs/config.example.env")

	// Render и другие PaaS задают PORT — берём его, если APP_PORT не задан явно
	appPort := getEnv("APP_PORT", "")
	if appPort == "" {
		appPort = getEnv("PORT", "8080")
	}

	cfg := &Config{
		AppPort:             appPort,
		AppEnv:              getEnv("APP_ENV", "development"),
		DBHost:              getEnv("DB_HOST", "127.0.0.1"),
		DBPort:              getEnv("DB_PORT", "5433"),
		DBUser:              getEnv("DB_USER", "postgres"),
		DBPassword:          getEnv("DB_PASSWORD", "postgres"),
		DBName:              getEnv("DB_NAME", "go_roadmap"),
		DBSSLMode:           getEnv("DB_SSLMODE", "disable"),
		JWTSecret:           getEnv("JWT_SECRET", "super-secret-key-change-me-in-production-please-32chars"),
		JWTAccessTTLMinutes: getEnvAsInt("JWT_ACCESS_TTL_MINUTES", 60),
		JWTRefreshTTLDays:   getEnvAsInt("JWT_REFRESH_TTL_DAYS", 7),
		CodeTimeoutSeconds:  getEnvAsInt("CODE_TIMEOUT_SECONDS", 8),
		CodeMemoryLimitMB:   getEnvAsInt("CODE_MEMORY_LIMIT_MB", 128),
	}
	return cfg, nil
}

func (c *Config) DSN() string {
	return "postgres://" + c.DBUser + ":" + c.DBPassword + "@" + c.DBHost + ":" + c.DBPort + "/" + c.DBName + "?sslmode=" + c.DBSSLMode
}

func getEnv(key, fallback string) string {
	if v := os.Getenv(key); v != "" {
		return v
	}
	return fallback
}

func getEnvAsInt(key string, fallback int) int {
	if v := os.Getenv(key); v != "" {
		if i, err := strconv.Atoi(v); err == nil {
			return i
		}
	}
	return fallback
}
