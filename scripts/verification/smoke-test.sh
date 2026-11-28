#!/usr/bin/env bash
set -euo pipefail

case "${1:-}" in
  web) url="http://127.0.0.1:5173/"; expected="Graph Research Labs" ;;
  api) url="http://127.0.0.1:8080/health"; expected="graph-api" ;;
  engine) url="http://127.0.0.1:8081/health"; expected="graph-engine" ;;
  ai) url="http://127.0.0.1:8000/health"; expected="graph-ai" ;;
  gateway) url="http://127.0.0.1:8088/gateway-health"; expected="graph-gateway" ;;
  *)
    printf 'Usage: %s {web|api|engine|ai|gateway} [url]\n' "$0" >&2
    exit 2
    ;;
esac

url="${2:-$url}"
body="$(curl --fail --silent --show-error --max-time 10 "$url")"
if [[ "$body" != *"$expected"* ]]; then
  printf 'Expected %s from %s\n' "$expected" "$url" >&2
  exit 1
fi
if [[ "$1" != web && ! "$body" =~ \"status\"[[:space:]]*:[[:space:]]*\"ok\" ]]; then
  printf 'Expected health status ok from %s\n' "$url" >&2
  exit 1
fi
printf '%s OK\n' "$url"
