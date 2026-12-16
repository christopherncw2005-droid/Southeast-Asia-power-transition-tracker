# ASEAN Power Transition Tracker

**How fast is Southeast Asia moving off coal, and what can Indonesia learn from its neighbours?**

This project analyses the electricity mix of the ten ASEAN members from 2000 to 2025, using Ember's open electricity data. The data is loaded into PostgreSQL, checked, and analysed in SQL. The results feed an Excel workbook and a Power BI dashboard, and are summarised in a one-page memo.

| Part | Status |
|---|---|
| PostgreSQL pipeline, quality checks and analysis | Done |
| Excel workbook | In progress |
| Power BI dashboard | In progress |
| Memo: what Indonesia can learn from its neighbours | In progress |

<!-- Add dashboard screenshots here once the report is built:
![Overview](docs/img/page1.png)
-->

## Key findings (2015 → 2024)

- **Indonesia went backwards.** Its clean share of electricity slipped from 15.9% to 14.8%, while coal rose from 53% to 68%. Coal supplied 90% of its 207 TWh of new demand, the largest increase of any member.
- **ASEAN is falling behind the world.** Clean sources met 36% of ASEAN's new demand, against 65% worldwide. The region's carbon intensity fell 2%, against 12% globally.
- **Vietnam shows how fast solar can scale.** It went from almost no solar to 18.7 GW, installing 11.7 GW in 2020 alone, and raised wind and solar to 14.7% of generation, level with the world.
- **Three members are improving faster than the world:** Thailand (+10.8 points of clean share), Malaysia (+9.8) and Vietnam (+8.8).

Details, tables and caveats are in [docs/findings.md](docs/findings.md).

## Questions

1. Who is moving fastest? The change in each member's clean share of generation.
2. What met the new demand? How much of each country's demand growth came from clean sources, and how much from coal and gas.
3. How fast are solar and wind growing? Capacity built against electricity generated, including the capacity factor.
4. How carbon-intensive is each country's electricity? Grams of CO₂e per kWh, against the world average.
5. Bonus: seasonal swings in hydro and coal, from the monthly data.

## How it's built

```
Ember CSVs ──► PostgreSQL ──────────────────────────────► exports/*.csv ──► Excel workbook
               raw → core (cleaned, ASEAN + benchmarks)                 └─► Power BI report
                    → quality checks
                    → analysis views (one per question)
```

- **SQL (PostgreSQL 16):** staging tables, an area and source dimension, eight automated data-quality checks (fuels sum to totals, shares sum to 100%, demand = generation + net imports, coverage), and analysis views using window functions, `FILTER` aggregates and `LAG`.
- **Validation:** headline numbers were recomputed independently from the raw CSV with pandas.
- **Excel (in progress):** pivot tables, XLOOKUP and SUMIFS, with a sheet that reconciles the workbook's figures against the SQL results.
- **Power BI (in progress):** a star schema (two dimensions, yearly and monthly facts) with DAX measures.

## Run it yourself

You need PostgreSQL (with `psql` on your PATH). Run these from the repository root:

```powershell
.\scripts\download_data.ps1      # fetch Ember's files into data/raw (about 46 MB)
.\scripts\build_database.ps1     # create the database, run all SQL, write exports/
```

On macOS or Linux, use `./scripts/download_data.sh` and `./scripts/build_database.sh` instead.

The CSVs in `exports/` are committed, so the analysis results can be used without running anything.

## Repository layout

```
sql/                      00–03 build and check, 10–14 one file per question, 20 exports, run_all.sql
scripts/                  download and build scripts (PowerShell and bash)
exports/                  cleaned extracts used by Excel and Power BI
excel/                    Excel workbook (in progress)
powerbi/                  Power BI report (in progress)
docs/findings.md          the numbers behind each finding
```

## Caveats

- Ember estimates the most recent year for some countries. Brunei, Laos and Myanmar end in 2024, which is why the comparisons use 2015–2024.
- Capacity figures end in 2024 for Indonesia and Vietnam.
- Ember's monthly data covers only five ASEAN members, and not Indonesia. It comes from different, often grid-only, sources, so compare monthly figures only with other monthly figures.
- "Clean" follows Ember's definition: renewables plus nuclear. Bioenergy counts as clean.

## Data and licence

Data: *Ember (2026), Yearly and Monthly Electricity Data*, licensed under CC BY 4.0 and downloaded 16 December 2026 (see [data/README.md](data/README.md)). Code: MIT.
