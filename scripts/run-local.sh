#!/usr/bin/env bash
# Run Daniel’s Real Estate locally with Docker Compose.
set -euo pipefail
[ -f .env ] || cp .env.example .env
docker compose up --build
