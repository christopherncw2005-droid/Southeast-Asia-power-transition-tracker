# Build the PostgreSQL database and write the CSV exports (Windows PowerShell).
# Needs PostgreSQL installed with psql on your PATH. Run from the repository root:
#   .\scripts\build_database.ps1            (uses user "postgres"; you'll be asked for its password)
#   .\scripts\build_database.ps1 -User me

param([string]$User = "postgres", [string]$Database = "asean_power")

$exists = psql -U $User -d postgres -tAc "SELECT 1 FROM pg_database WHERE datname = '$Database'"
if ($exists -ne "1") { createdb -U $User $Database }
New-Item -ItemType Directory -Force -Path "exports" | Out-Null
psql -U $User -d $Database -f sql/run_all.sql
