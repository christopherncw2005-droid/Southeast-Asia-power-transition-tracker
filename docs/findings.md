# Findings

All figures come from the SQL views in `sql/` (Ember data downloaded 16 December 2026), and were cross-checked against the raw CSV with pandas. "Clean" means renewables plus nuclear, as Ember defines it. Comparisons run 2015 → 2024, the latest year with data for all ten members.

## 1. Who is moving fastest? (`analysis.q1_clean_share`)

| Member | Clean share 2015 | Clean share 2024 | Change | Coal share 2024 |
|---|---:|---:|---:|---:|
| Thailand | 11.0% | 21.8% | +10.8 pts | 15.3% |
| Malaysia | 10.0% | 19.8% | +9.8 pts | 42.4% |
| Vietnam | 34.8% | 43.6% | +8.8 pts | 49.2% |
| Singapore | 2.9% | 5.0% | +2.1 pts | 1.0% |
| Brunei | 0.0% | 0.2% | +0.1 pts | 19.8% |
| **Indonesia** | **15.9%** | **14.8%** | **−1.0 pts** | **68.4%** |
| Philippines | 25.4% | 23.5% | −1.9 pts | 61.5% |
| Myanmar | 59.5% | 50.4% | −9.0 pts | 5.3% |
| Laos | 86.0% | 76.7% | −9.3 pts | 23.3% |
| Cambodia | 49.0% | 35.7% | −13.3 pts | 60.9% |
| ASEAN | 19.3% | 25.5% | +6.2 pts | 47.4% |
| World | 33.5% | 40.7% | +7.3 pts | 34.2% |

- Only three members (Thailand, Malaysia, Vietnam) grew their clean share faster than the world did.
- Indonesia's clean share went backwards while its coal share rose from 53.3% to 68.4%.
- Vietnam took wind and solar from 0.1% to 14.7% of generation. The world reached 15.1%.
- Hydro-heavy Laos, Myanmar and Cambodia lost clean share as demand outgrew new dams.

## 2. What met the new demand? (`analysis.q2_demand_growth`)

| Area | Demand growth 2015–2024 | Met by clean | Met by coal |
|---|---:|---:|---:|
| **Indonesia** | +207.2 TWh (+69%) | 13% | **90%** |
| Vietnam | +151.3 TWh (+93%) | 52% | 64% |
| Thailand | +53.2 TWh (+27%) | 51% | −2% (coal fell) |
| Malaysia | +60.0 TWh (+40%) | 45% | 43% |
| Philippines | +46.7 TWh (+57%) | 20% | 91% |
| ASEAN | +560.3 TWh (+58%) | 36% | 66% |
| World | +7,057 TWh (+29%) | 65% | 19% |

- Indonesia added more demand than any other member (207 TWh), and coal supplied 187 TWh of it.
- Across the world, clean sources met 65% of new demand. In ASEAN they met 36%.
- Thailand met half its growth with clean power and also imported 20 TWh more, much of it hydropower from Laos. That is why Laos generates far more clean power than it uses.

Shares can add up to more than 100%. When gas falls, coal can cover more than the growth itself (Vietnam: coal +96 TWh, gas −26 TWh).

## 3. Solar and wind take-off (`analysis.q3_solar_wind_summary`)

| Member | Solar 2015 | Solar 2024 | Biggest build year | Solar capacity factor 2022–24 |
|---|---:|---:|---|---:|
| Vietnam | 0.01 GW | 18.67 GW | 2020 (+11.7 GW) | 19.8% |
| Thailand | 1.42 GW | 3.39 GW | 2025 (+3.5 GW) | 23.0% |
| Malaysia | 0.22 GW | 3.07 GW | 2024 (+0.65 GW) | 23.2% |
| Philippines | 0.17 GW | 2.99 GW | 2024 (+1.2 GW) | 28.6% |
| **Indonesia** | **0.08 GW** | **0.94 GW** | 2023 (+0.3 GW) | 20.6% |

- In 2020 alone, Vietnam installed 11.7 GW of solar, almost as much as the other nine members had in total by 2024 (12.9 GW). Much of it was connected late in the year, ahead of a feed-in tariff deadline at the end of 2020. Vietnam also added 6 GW of wind, peaking at +3.6 GW in 2021.
- Indonesia, the region's largest power market, had under 1 GW of solar in 2024, and wind and solar made up 0.4% of its generation.
- Vietnam's 2020 capacity factor (11.8%) looks low only because plants were connected late in the year. The method averages start- and end-of-year capacity, and the 2021–2024 values settle around 19–20%.
- Myanmar's solar capacity factor (47.6%) is flagged as implausible: its recorded capacity is probably incomplete.

## 4. Emissions intensity (`analysis.q4_intensity_summary`)

| Area | 2015 (g CO₂e/kWh) | 2024 | Change | vs world 2024 |
|---|---:|---:|---:|---:|
| **Indonesia** | 689 | **710** | +3% | +238 |
| Philippines | 546 | 607 | +11% | +135 |
| Malaysia | 669 | 604 | −10% | +132 |
| Thailand | 584 | 525 | −10% | +52 |
| Vietnam | 487 | 477 | −2% | +5 |
| ASEAN | 597 | 584 | −2% | +112 |
| World | 534 | 472 | −12% | 0 |

- The world cut the carbon intensity of its electricity by 12% in nine years, while ASEAN cut it by 2%.
- Indonesia's electricity got dirtier per kWh, and its power-sector emissions rose 74% (207 → 360 Mt).

## Bonus: seasons (`analysis.q5_monthly_profile`, five members with monthly data)

- In Vietnam, hydro supplies about 43% of electricity in August–October but only about 19–24% in March–May. In the dry months coal fills the gap (about 56% of generation, against about 38% in the wet months).
- Weak hydro in early 2026 pushed Vietnam's clean share over the latest 12 months down to 41.5%, from 45.1% the year before.
- Indonesia is not in Ember's monthly data, so it can't be compared here.

## Caveats

- Ember models and estimates the most recent year for some countries; later downloads can revise figures.
- Capacity figures end in 2024 for Indonesia and Vietnam.
- Indonesia is not in Ember's monthly data.
