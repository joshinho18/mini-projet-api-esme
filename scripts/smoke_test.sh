#!/usr/bin/env bash
set -euo pipefail

# Usage:
# API_URL=https://mini-projet-api-xxxxx.a.run.app ./scripts/smoke_test.sh

: "${API_URL:?API_URL is required}"

echo ">>> GET /hello"
curl -fsS "${API_URL}/hello" | python3 -m json.tool

echo ">>> GET /status"
curl -fsS "${API_URL}/status" | python3 -m json.tool

echo ">>> POST /data"
curl -fsS -X POST "${API_URL}/data" \
  -H "Content-Type: application/json" \
  -d '{"name":"test","value":"smoke"}' | python3 -m json.tool

echo ">>> GET /data"
curl -fsS "${API_URL}/data" | python3 -m json.tool

echo ">>> GET /poem"
curl -fsS "${API_URL}/poem?topic=cloud%20run" | python3 -m json.tool

echo ">>> Smoke test passed"
