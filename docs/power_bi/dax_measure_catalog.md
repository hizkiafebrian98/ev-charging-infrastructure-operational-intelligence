# DAX Measure Catalog

## Conventions
Measures are grouped by analytical domain. They are evaluated under the current Power BI filter context. Display-folder organization completed for weather measures: `CHARGED - Weather Impact`.

## CHARGED — Site performance

| Measure | Definition |
|---|---|
| `Total Energy (kWh)` | Sum of site-level observed energy. |
| `Total Charging Duration (Hours)` | Sum of observed charging duration. |
| `Total Sites` | Distinct site count. |
| `Average Energy per Site (kWh)` | Total energy divided by site count. |
| `Average Charging Power (kW)` | Total energy divided by total duration. |
| `Zero Activity Sites` | Distinct sites with zero total energy. |
| `Active Sites` | Total sites less zero-activity sites. |
| `Active Site Percentage` | Active sites divided by total sites. |
| `Site Energy Rank` | Dense descending site-energy rank. |

Core formulas:

```dax
Total Energy (kWh) =
SUM('analytics vw_charged_site_performance'[total_energy_kwh])

Total Charging Duration (Hours) =
SUM('analytics vw_charged_site_performance'[total_duration_hours])

Total Sites =
DISTINCTCOUNT('analytics vw_charged_site_performance'[site_id])

Average Energy per Site (kWh) =
DIVIDE([Total Energy (kWh)], [Total Sites])

Average Charging Power (kW) =
DIVIDE([Total Energy (kWh)], [Total Charging Duration (Hours)])

Zero Activity Sites =
CALCULATE(
    DISTINCTCOUNT('analytics vw_charged_site_performance'[site_id]),
    'analytics vw_charged_site_performance'[total_energy_kwh] = 0
)

Active Sites =
[Total Sites] - [Zero Activity Sites]

Active Site Percentage =
DIVIDE([Active Sites], [Total Sites])
```

`Site Energy Rank` uses `RANKX(ALL(site_id), CALCULATE(SUM(total_energy_kwh)), , DESC, DENSE)` over `vw_charged_site_performance`.

Validated baselines: 7,164,856.795 kWh; 1,031,101.565 hours; 229 sites; 5 zero-activity sites (128, 143, 155, 156, 178); 224 active sites; 97.82% active; average energy/site approximately 31,287.58 kWh; average power approximately 6.95 kW. Site 33 ranked first with approximately 623,872.47 kWh (8.71% of network energy).

## AFDC — Annual inventory

Measures:
- `AFDC Station Count`
- `AFDC Net Station Change`
- `AFDC YoY Growth (%)`
- `AFDC Level 1 EVSE Count`
- `AFDC Level 2 EVSE Count`
- `AFDC DC Fast EVSE Count`
- `AFDC Total EVSE Count`
- `AFDC Level 1 EVSE Share (%)`
- `AFDC Level 2 EVSE Share (%)`
- `AFDC DC Fast EVSE Share (%)`
- `AFDC Total EVSE Share (%)`
- `AFDC Level 1 Reporting Count`
- `AFDC Level 2 Reporting Count`
- `AFDC DC Fast Reporting Count`
- `AFDC Total Reporting Count`

Each count is a `SUM` of its corresponding column in `analytics vw_afdc_annual_inventory`. YoY growth is `DIVIDE(AVERAGE([yoy_growth_pct]), 100)`. Equipment shares divide the relevant equipment count by total EVSE count. Total EVSE count is the sum of Level 1, Level 2, and DC Fast EVSE counts. Total reporting count sums the three category reporting counts.

Validated annual station counts (2020–2026): 27,409; 31,895; 50,412; 57,798; 69,390; 80,684; 84,538.

Interpretation: EVSE counts are equipment counts. Category reporting counts are station counts reporting a given category and may overlap; their sum is not necessarily unique stations. Do not sum annual snapshots across years as unique station/equipment totals.

## AFDC — State inventory

Measures:
- `AFDC State Station Count`: sum of `station_count`.
- `AFDC State Inventory Share (%)`: average of `state_inventory_share_pct` divided by 100.
- `AFDC National State-Coded Station Count`: iterates snapshot years and takes the maximum state-coded national count per year.
- `AFDC Total State Inventory Share (%)`: sums state shares across visible state codes.
- `AFDC State Station Rank`: dense descending rank of state station count across all state codes.

All source columns are from `analytics vw_afdc_state_inventory`.

Interpretation: state share uses the state-coded inventory denominator. A total near 100% may have small rounding differences and should not automatically be described as a share of all national records if some records are not state-coded.

## AFDC — Station details

Measures:
- `AFDC Detailed Station Count`: distinct station IDs.
- `AFDC Detailed Level 1 EVSE Count`: sum of `ev_level1_evse_num`.
- `AFDC Detailed Level 2 EVSE Count`: sum of `ev_level2_evse_num`.
- `AFDC Detailed DC Fast EVSE Count`: sum of `ev_dc_fast_count`.
- `AFDC Detailed Total EVSE Count`: sum of the three equipment measures.
- `AFDC Stations with Level 1`: distinct stations with Level 1 count greater than zero.
- `AFDC Stations with Level 2`: distinct stations with Level 2 count greater than zero.
- `AFDC Stations with DC Fast`: distinct stations with DC Fast count greater than zero.
- `AFDC Stations with Any EVSE`: iterates station IDs, sums all three equipment fields with `COALESCE(...,0)`, and counts stations with a positive total.
- `AFDC Stations without EVSE`: detailed station count minus stations with any EVSE.
- `AFDC No EVSE Flag`: 1 when `AFDC Stations with Any EVSE` equals zero; otherwise 0.
- `AFDC Station-Year Total EVSE`: sum of the three equipment columns with nulls treated as zero.

Validated 2026 values: 84,538 detailed stations; 84,520 with reported EVSE; 18 with blank equipment-count fields; 271,783 total EVSE (3,024 Level 1; 198,419 Level 2; 70,340 DC Fast). The 18 records have `fuel_type_code = ELEC`; they are missing equipment-count information, not confirmed zero-equipment stations.

For station-level flags and counts, use the station-details view's own `snapshot_year` in the tested station-level visuals. The DimYear filter produced an incorrect filter context in that specific validation.

## CHARGED — Temporal patterns

Measures:
- `CHARGED Temporal Total Energy (kWh)`
- `CHARGED Temporal Total Duration (Hours)`
- `CHARGED Temporal Observation Count`
- `CHARGED Temporal Avg Energy per Observation (kWh)`
- `CHARGED Temporal Avg Duration per Observation (Hours)`
- `CHARGED Temporal Active Sites`
- `CHARGED Temporal Active Days`
- `CHARGED Temporal Avg Daily Network Energy (kWh)`

Total measures sum the corresponding fields from `analytics vw_charged_temporal_patterns`. Average-per-observation measures divide the relevant total by observation count.

`CHARGED Temporal Active Days` is grain-aware:
- hourly: `MAX(active_day_count)`;
- weekly: `SUM(active_day_count)`;
- monthly: `SUM(active_day_count)`;
- otherwise blank.

Average daily network energy divides total energy by the grain-aware active-day measure.

The view remains disconnected. Filter `temporal_grain` explicitly. The same data is represented at hourly, weekly, and monthly grains; never add totals across grains. Validated active days: 183 for each grain. Validated totals at each grain: 7,164,856.795 kWh; 1,031,101.565 hours; 1,005,768 observations.

## CHARGED — Weather impact

### Network measures
- `CHARGED Weather Total Energy (kWh)`: sum of `total_energy_kwh`.
- `CHARGED Weather Total Duration (Hours)`: sum of `total_duration_hours`.
- `CHARGED Weather Observation Count`: sum of `observation_count` (charging observations).
- `CHARGED Weather Avg Energy per Observation (kWh)`: weather-view energy divided by charging observations.
- `CHARGED Weather Avg Duration per Observation (Hours)`: weather-view duration divided by charging observations.
- `CHARGED Weather Record Count`: `COUNTROWS('analytics vw_charged_weather_impact')`.

### Average weather-variable measures
Each is an `AVERAGE` of the corresponding field in `analytics vw_charged_weather_impact`:
- `CHARGED Weather Avg Temperature` → `temp`
- `CHARGED Weather Avg Feels Like` → `feelslike`
- `CHARGED Weather Avg Humidity (%)` → `humidity`
- `CHARGED Weather Avg Precipitation` → `precip`
- `CHARGED Weather Avg Wind Speed` → `windspeed`
- `CHARGED Weather Avg Wind Gust` → `windgust`
- `CHARGED Weather Avg Cloud Cover (%)` → `cloudcover`
- `CHARGED Weather Avg Visibility` → `visibility`
- `CHARGED Weather Avg Solar Radiation` → `solarradiation`
- `CHARGED Weather Avg Solar Energy` → `solarenergy`
- `CHARGED Weather Avg UV Index` → `uvindex`
- `CHARGED Weather Avg Dew Point` → `dew`
- `CHARGED Weather Avg Pressure` → `pressure`
- `CHARGED Weather Avg Wind Direction` → `winddir`
- `CHARGED Weather Avg Snow Depth` → `snowdepth`
- `CHARGED Weather Avg Snow` → `snow`

### Precipitation measures
- `CHARGED Weather Precipitation Observations`: count of weather-view rows where `has_precipitation = TRUE()`.
- `CHARGED Weather Non-Precipitation Observations`: weather record count less precipitation observation count.
- `CHARGED Weather Precipitation Percentage (%)`: precipitation observations divided by weather record count.
- `CHARGED Weather Non-Precipitation Percentage (%)`: non-precipitation observations divided by weather record count.

Correct denominator is weather records (4,392), not charging observations (1,005,768). Validated counts: 71 rain observations; 4,321 non-precipitation observations. Percentages: 1.6166% and 98.3834%, respectively.

## Interpretation and formatting notes
- Weather measure units were not confirmed from authoritative source metadata during modelling; do not add assumed units to labels.
- Arithmetic average wind direction is not a circular mean.
- The source weather table contains zero snowfall and zero snow-depth observations.
- Weather associations are observational, not causal.
- Percentages with small values should be formatted with enough decimal places; precipitation percentages were displayed to four decimal places.
