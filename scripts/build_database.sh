#!/usr/bin/env bash
# Build the PostgreSQL database and write the CSV exports (macOS / Linux).
# Run from the repository root:  ./scripts/build_database.sh [database_name]
set -euo pipefail
db="${1:-asean_power}"
psql -d postgres -tAc "SELECT 1 FROM pg_database WHERE datname = '$db'" | grep -q 1 || createdb "$db"
mkdir -p exports
psql -d "$db" -f sql/run_all.sql
