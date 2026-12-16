# Data

| File | Source | Licence |
|---|---|---|
| `raw/release_generation_yearly_global.csv` | Ember, [Yearly Electricity Data](https://ember-energy.org/data/yearly-electricity-data) | CC BY 4.0 |
| `raw/release_generation_monthly_global.csv` | Ember, [Monthly Electricity Data](https://ember-energy.org/data/monthly-electricity-data) | CC BY 4.0 |

Downloaded on 16 December 2026, in the file format Ember introduced in July 2026 (one row per area, period and electricity source; metrics as columns).

The raw files (about 46 MB together) are not committed. Run `scripts/download_data.ps1` (Windows) or `scripts/download_data.sh` to fetch them. Ember revises its data, so a later download can give slightly different numbers.

The `exports/` folder holds the cleaned extracts for ASEAN and the benchmarks. These are small and are committed, so the Excel workbook and Power BI report open without rebuilding the database.

Attribution: *Ember (2026). Yearly and Monthly Electricity Data. Licensed under CC BY 4.0.*
