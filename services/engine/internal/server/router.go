package server

import (
	"log/slog"
	"net/http"
	"time"

	"github.com/gin-gonic/gin"
)

func NewRouter(logger *slog.Logger) *gin.Engine {
	router := gin.New()
	_ = router.SetTrustedProxies(nil)
	router.Use(func(c *gin.Context) {
		start := time.Now()
		c.Next()
		logger.Info("HTTP request", "method", c.Request.Method, "route", c.FullPath(),
			"status", c.Writer.Status(), "duration", time.Since(start))
	})
	router.Use(gin.CustomRecoveryWithWriter(nil, func(c *gin.Context, _ any) {
		logger.Error("HTTP handler panicked", "method", c.Request.Method, "route", c.FullPath())
		c.AbortWithStatus(http.StatusInternalServerError)
	}))

	router.GET("/", func(c *gin.Context) {
		c.JSON(http.StatusOK, gin.H{"service": "graph-engine"})
	})
	health := func(c *gin.Context) {
		c.JSON(http.StatusOK, gin.H{
			"service":   "graph-engine",
			"status":    "ok",
			"timestamp": time.Now().UTC().Format(time.RFC3339),
		})
	}
	router.GET("/health", health)
	return router
}
