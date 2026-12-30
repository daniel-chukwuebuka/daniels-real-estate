#!/usr/bin/env bash
# Run frontend build + backend tests for Daniel’s Real Estate.
set -euo pipefail
(cd frontend && npm install --no-audit --no-fund && npm run build)
(cd backend && python3 -m pytest -q)
echo "All tests passed."
