#!/usr/bin/env bash
# Build Daniel’s Real Estate Docker images locally. Usage: ./scripts/build-images.sh [tag]
set -euo pipefail
TAG="${1:-latest}"
docker build -t "daniels-real-estate-frontend:${TAG}" ./frontend
docker build -t "daniels-real-estate-backend:${TAG}" ./backend
echo "Built daniels-real-estate-frontend:${TAG} and daniels-real-estate-backend:${TAG}"
