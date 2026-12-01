# Power BI Model Validation

## Core CHARGED reconciliation

| Metric | Validated result |
|---|---:|
| Total energy | 7,164,856.795 kWh |
| Total charging duration | 1,031,101.565 hours |
| Charging observations | 1,005,768 |
| Weather records | 4,392 |
| Average energy per charging observation | ~7.12 kWh |
| Average duration per charging observation | ~1.03 hours |

Core energy, duration, and charging-observation totals in the weather-impact view reconciled with the other CHARGED analytical views.

## AFDC validation
Annual station counts (2020–2026): 27,409; 31,895; 50,412; 57,798; 69,390; 80,684; 84,538.
2026 station details: 84,538 stations; 84,520 with reported EVSE; 18 with blank equipment-count fields. Those 18 are not confirmed zero-equipment stations.

## CHARGED site validation
`DimSite` contains 229 IDs. The site-performance and spatial-intelligence views contain matching ID sets; both set-difference checks returned zero mismatches.

## Temporal validation
The grain-aware active-day measure returned 183 days for hourly, weekly, and monthly grains. Energy, duration, and observation totals are repeated representations of the same underlying data. Do not total across grains.

## Weather and precipitation validation
Source `charged.weather_hourly` and the weather-impact view each contain 4,392 hourly records.
- Precipitation records: 71.
- Missing precipitation values: 0.
- Non-null precipitation type records: 71.
- Single type: `['rain']`.
- Rain precipitation range: 0.01–7.957.
- Snowfall records: 0.
- Snow-depth records: 0.

Corrected Power BI measures use weather records, not charging observations, as the denominator:
- Rain: 71 / 4,392 = 1.6166%.
- Non-precipitation: 4,321 / 4,392 = 98.3834%.

The earlier percentage based on 1,005,768 charging observations was invalid and has been corrected.

## Date-dimension validation

| Month 2023 | Expected hourly records | Power BI | PostgreSQL |
|---|---:|---:|---:|
| April | 720 | 720 | 720 |
| May | 744 | 744 | 744 |
| June | 720 | 720 | 720 |
| July | 744 | 744 | 744 |
| August | 744 | 744 | 744 |
| September | 720 | 720 | 720 |
| **Total** | **4,392** | **4,392** | **4,392** |

September precipitation observations: Power BI 9; PostgreSQL 9.

## Recorded weather averages
The full-period Power BI card values were:
- Temperature 19.91; feels-like 19.93; humidity 69.03; precipitation 0.02.
- Wind speed 4.66; wind gust 17.77; cloud cover 41.80; visibility 14.59.
- Solar radiation 179.99; solar energy 0.65; UV index 1.78; dew point 13.63.
- Pressure 1,013.86; arithmetic wind-direction average 204.65.
- Snow depth 0.00; snow 0.00.

Units were not confirmed from authoritative source metadata in this modelling work. Snow and snow-depth source values were zero in all 4,392 records. Wind direction requires circular-statistics treatment for a meaningful mean.

## Validation scope
The six monthly weather-record counts and September precipitation count were reconciled. This is not an exhaustive test of every measure under every possible filter combination. Weather averages should be interpreted with their source grain and missing-value behavior in mind.
