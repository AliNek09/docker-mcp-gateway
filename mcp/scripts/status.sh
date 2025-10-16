#!/usr/bin/env bash
set -euo pipefail
# Container status
docker ps --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}' | sed '1q;d;'; docker ps --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}'
# Gateway port check
if command -v ss >/dev/null 2>&1; then ss -ltn | grep ":7350" || true; else netstat -ltn | grep ":7350" || true; fi
