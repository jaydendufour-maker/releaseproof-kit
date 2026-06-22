#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

cleanup() {
  npx supabase db reset >/dev/null 2>&1 || true
}
trap cleanup EXIT

echo "[1/4] Resetting the local database"
npx supabase db reset >/dev/null

echo "[2/4] Proving the safe policies pass"
npx supabase test db

db_container="$(docker ps --format '{{.Names}}' | awk '/^supabase_db_releaseproof-kit$/ {print; exit}')"
if [[ -z "$db_container" ]]; then
  echo "Could not find the local Supabase database container" >&2
  exit 1
fi

echo "[3/4] Injecting a deliberate cross-tenant regression"
docker exec -i "$db_container" psql -U postgres -d postgres \
  < supabase/fixtures/unsafe_cross_tenant_policy.sql >/dev/null

echo "[4/4] Proving the release gate blocks it"
if npx supabase test db; then
  echo "ERROR: the deliberate regression was not detected" >&2
  exit 1
fi

echo "PASS: safe policy was green and the injected data leak was blocked by the gate"
