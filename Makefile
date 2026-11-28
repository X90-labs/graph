# Convenience layer over the native toolchains. Each target calls a script from
# package.json (`bun run <name>`), so a command is defined once and also works on
# hosts without make. Targets that need another operating system stop with a
# BLOCKED message instead of failing halfway.

UNAME_S := $(shell uname -s 2>/dev/null || echo unknown)
ifeq ($(UNAME_S),Linux)
HOST := linux
else ifeq ($(UNAME_S),Darwin)
HOST := macos
else ifneq (,$(findstring NT,$(UNAME_S)))
HOST := windows
else
HOST := unknown
endif

COMPOSE := docker compose

# $(call require_host,<host>,<target>)
define require_host
	@if [ "$(HOST)" != "$(1)" ]; then \
		echo "BLOCKED: '$(2)' needs a $(1) host; this host is $(HOST). Use the matching CI runner (see docs/development/ci.md)." >&2; \
		exit 1; \
	fi
endef

.DEFAULT_GOAL := help
.PHONY: help setup doctor web windows windows-check linux macos android ios api engine ai db gateway \
	dev test lint format build status logs down

help: ## List the targets
	@grep -E '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | sed -E 's/:.*## /\t/' | column -t -s "$$(printf '\t')"

setup: ## Install workspace, Python, and Go dependencies from the lockfiles
	bun install --frozen-lockfile
	cd services/ai && uv sync --locked
	cd services/engine && go mod download

doctor: ## Report which toolchains are installed (changes nothing)
	bash scripts/setup/check-environment.sh all

web: ## Run the SvelteKit app natively
	bun run dev:web

api: ## Run the NestJS API natively on Bun
	bun run dev:api

engine: ## Run the Go engine natively
	bun run dev:engine

ai: ## Run the FastAPI AI service natively with uv
	bun run dev:ai

windows: ## Run the Windows desktop app (Windows host only)
	$(call require_host,windows,windows)
	bun run dev:desktop-windows

windows-check: ## Format, check, lint and test the Rust workspace (any host with Rust)
	bun run check:desktop-windows

linux: ## Run the Linux desktop app (Linux host only)
	$(call require_host,linux,linux)
	bun run dev:desktop-linux

macos: ## Run the macOS desktop app (macOS host only)
	$(call require_host,macos,macos)
	bun run dev:desktop-macos

android: ## Install and launch the Android app on the selected device
	bun run dev:android

ios: ## Generate the Xcode project and build for the simulator (macOS host only)
	$(call require_host,macos,ios)
	bun run build:ios

db: ## Start MySQL only
	$(COMPOSE) up -d --wait mysql

gateway: ## Start the Nginx gateway only
	$(COMPOSE) up -d --wait nginx

dev: ## Start web, api, engine, ai, mysql and nginx in Docker
	bun run docker:full

test: ## Test every component that runs on this host
	bun run test:web
	bun run test:api
	bun run test:engine
	bun run test:ai
	@if command -v cargo >/dev/null 2>&1; then bun run test:desktop-windows; else echo "skipped: cargo not installed (desktop-windows)"; fi

lint: ## Lint and type-check every component that runs on this host
	bun run check:web
	cd services/api && bun run typecheck && bun run lint
	cd services/engine && go vet ./... && test -z "$$(gofmt -l .)"
	cd services/ai && uv run --locked ruff check . && uv run --locked ruff format --check .
	bun run check:contracts
	@if command -v cargo >/dev/null 2>&1; then cargo fmt --all -- --check && cargo clippy --workspace --all-targets --locked -- -D warnings; else echo "skipped: cargo not installed (desktop-windows)"; fi

format: ## Format every component that runs on this host
	bun run format:web
	bun run format:api
	bun run format:engine
	bun run format:ai
	@if command -v cargo >/dev/null 2>&1; then bun run format:desktop-windows; else echo "skipped: cargo not installed (desktop-windows)"; fi

build: ## Build web, api, engine and ai
	bun run build:web
	bun run build:api
	bun run build:engine
	bun run build:ai

status: ## Show Compose containers
	$(COMPOSE) ps -a

logs: ## Show recent logs of every Compose service
	$(COMPOSE) --profile '*' logs --tail 100

down: ## Remove Compose containers and networks; named volumes are kept
	$(COMPOSE) --profile '*' down
