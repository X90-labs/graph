package config

import (
	"fmt"
	"net"
	"os"
	"strconv"
)

type Config struct {
	Environment string
	Address     string
}

func Load() (Config, error) {
	port, err := strconv.ParseUint(envOr("ENGINE_PORT", "8081"), 10, 16)
	if err != nil || port == 0 {
		return Config{}, fmt.Errorf("ENGINE_PORT must be an integer from 1 to 65535")
	}
	return Config{
		Environment: envOr("APP_ENV", "development"),
		Address:     net.JoinHostPort(envOr("ENGINE_HOST", "127.0.0.1"), strconv.FormatUint(port, 10)),
	}, nil
}

func envOr(name, fallback string) string {
	if value := os.Getenv(name); value != "" {
		return value
	}
	return fallback
}
