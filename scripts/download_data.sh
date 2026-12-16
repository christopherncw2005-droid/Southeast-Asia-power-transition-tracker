#!/usr/bin/env bash
# Download Ember's yearly and monthly electricity data into data/raw (macOS / Linux).
# Run from the repository root:  ./scripts/download_data.sh
set -euo pipefail
base="https://files.ember-energy.org/public-downloads/generation/outputs"
mkdir -p data/raw
for f in release_generation_yearly_global.csv release_generation_monthly_global.csv; do
  echo "Downloading $f ..."
  curl -fsSL "$base/$f" -o "data/raw/$f"
done
echo "Done. Files are in data/raw/"
