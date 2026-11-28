package main

import (
	"net"
	"net/http"
	"time"

	"graph.local/engine/internal/config"
)

// healthcheck probes the local listener and returns a process exit code. The
// runtime image is scratch, so it has no curl or shell for a Compose health
// check to use. Run it as `graph-engine healthcheck`.
func healthcheck() int {
	cfg, err := config.Load()
	if err != nil {
		return 1
	}
	_, port, err := net.SplitHostPort(cfg.Address)
	if err != nil {
		return 1
	}
	client := http.Client{Timeout: 3 * time.Second}
	response, err := client.Get("http://127.0.0.1:" + port + "/health")
	if err != nil {
		return 1
	}
	defer response.Body.Close()
	if response.StatusCode != http.StatusOK {
		return 1
	}
	return 0
}
