package main

import (
	"context"
	"log"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"github.com/gin-gonic/gin"
	"github.com/jackc/pgx/v5/pgxpool"
	"go-roadmap-platform/internal/config"
	"go-roadmap-platform/internal/handler"
	"go-roadmap-platform/internal/middleware"
	"go-roadmap-platform/internal/repository"
	"go-roadmap-platform/internal/service"
	"go-roadmap-platform/pkg/jwt"
)

func main() {
	cfg, err := config.Load()
	if err != nil {
		log.Fatal("config load:", err)
	}

	// Подключение к PostgreSQL
	ctx := context.Background()
	pool, err := pgxpool.New(ctx, cfg.DSN())
	if err != nil {
		log.Fatal("db connect:", err)
	}
	defer pool.Close()

	if err := pool.Ping(ctx); err != nil {
		log.Fatal("db ping:", err)
	}
	log.Println("Connected to PostgreSQL")

	// JWT
	tokenManager := jwt.NewManager(cfg.JWTSecret, cfg.JWTAccessTTLMinutes, cfg.JWTRefreshTTLDays)

	// Repositories
	userRepo := repository.NewUserRepository(pool)
	roadmapRepo := repository.NewRoadmapRepository(pool)
	progressRepo := repository.NewProgressRepository(pool)

	// Services
	authService := service.NewAuthService(userRepo, tokenManager)
	roadmapService := service.NewRoadmapService(roadmapRepo, progressRepo)
	progressService := service.NewProgressService(progressRepo)
	codeService := service.NewCodeExecutionService(cfg.CodeTimeoutSeconds)

	// Handlers
	authHandler := handler.NewAuthHandler(authService)
	roadmapHandler := handler.NewRoadmapHandler(roadmapService)
	progressHandler := handler.NewProgressHandler(progressService)
	codeHandler := handler.NewCodeHandler(codeService)

	// Router
	r := gin.Default()

	// Раздача статики (простой фронтенд)
	r.Static("/static", "./web/static")
	r.StaticFile("/", "./web/index.html")
	r.StaticFile("/login", "./web/login.html")
	r.StaticFile("/roadmap", "./web/roadmap.html")
	r.StaticFile("/topic", "./web/topic.html")
	r.StaticFile("/dashboard", "./web/dashboard.html")

	// CORS
	r.Use(func(c *gin.Context) {
		c.Header("Access-Control-Allow-Origin", "*")
		c.Header("Access-Control-Allow-Methods", "GET, POST, PUT, DELETE, OPTIONS")
		c.Header("Access-Control-Allow-Headers", "Origin, Content-Type, Authorization")
		if c.Request.Method == "OPTIONS" {
			c.AbortWithStatus(204)
			return
		}
		c.Next()
	})

	api := r.Group("/api/v1")
	{
		// Публичные
		api.POST("/auth/register", authHandler.Register)
		api.POST("/auth/login", authHandler.Login)

		// Roadmap можно смотреть и без авторизации
		api.GET("/roadmap", roadmapHandler.GetRoadmap)
		api.GET("/topics/:id", roadmapHandler.GetTopic)

		// Запуск кода
		api.POST("/code/run", codeHandler.Run)

		// Защищённые
		auth := api.Group("")
		auth.Use(middleware.Auth(tokenManager))
		{
			auth.POST("/progress/topics/:id/complete", progressHandler.CompleteTopic)
			auth.POST("/progress/tasks/:id/complete", progressHandler.CompleteTask)
			auth.GET("/progress/summary", progressHandler.Summary)
		}
	}

	// Health
	r.GET("/health", func(c *gin.Context) {
		c.JSON(http.StatusOK, gin.H{"status": "ok"})
	})

	// Запуск сервера с graceful shutdown
	srv := &http.Server{
		Addr:    ":" + cfg.AppPort,
		Handler: r,
	}

	go func() {
		log.Println("Server starting on :" + cfg.AppPort)
		log.Println("Open http://localhost:" + cfg.AppPort)
		if err := srv.ListenAndServe(); err != nil && err != http.ErrServerClosed {
			log.Fatal("server:", err)
		}
	}()

	// Ожидание сигнала
	quit := make(chan os.Signal, 1)
	signal.Notify(quit, syscall.SIGINT, syscall.SIGTERM)
	<-quit
	log.Println("Shutting down...")

	ctxShutdown, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	if err := srv.Shutdown(ctxShutdown); err != nil {
		log.Fatal("shutdown:", err)
	}
	log.Println("Server stopped")
}
