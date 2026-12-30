#!/usr/bin/env bash
# Run Alembic migrations. Locally: DATABASE_URL=... ./scripts/migrate.sh
# On ECS, run as a one-off task with the backend image and command: alembic upgrade head
set -euo pipefail
cd backend
alembic upgrade head
echo "Migrations applied."
