#!/usr/bin/env bash
# Tag and push Daniel’s Real Estate images to ECR.
# Usage: ECR_FRONTEND=<repo-url> ECR_BACKEND=<repo-url> ./scripts/push-images.sh [tag]
set -euo pipefail
TAG="${1:-$(git rev-parse --short HEAD 2>/dev/null || echo latest)}"
: "${ECR_FRONTEND:?Set ECR_FRONTEND to the frontend ECR repository URL}"
: "${ECR_BACKEND:?Set ECR_BACKEND to the backend ECR repository URL}"
./scripts/build-images.sh "$TAG"
docker tag "daniels-real-estate-frontend:${TAG}" "${ECR_FRONTEND}:${TAG}"
docker tag "daniels-real-estate-backend:${TAG}" "${ECR_BACKEND}:${TAG}"
docker push "${ECR_FRONTEND}:${TAG}"
docker push "${ECR_BACKEND}:${TAG}"
echo "Pushed tag ${TAG}. Deploy with this image_tag in Terraform or the manual GitHub workflow."
