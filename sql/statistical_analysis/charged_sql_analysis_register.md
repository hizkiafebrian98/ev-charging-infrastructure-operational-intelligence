# CHARGED SQL Analysis Register

## 1. Purpose

This register documents the nine SQL analysis scripts prepared for the CHARGED operational dataset.

It records each script's analytical purpose, source tables or views, analytical grain, and division of work between PostgreSQL and Python.

**Recovery status:** The nine scripts are reconstructed documentation based on the available project conversation and historical findings. They are not verified verbatim copies of the original pgAdmin queries. Their documentation does not imply that the queries have been re-executed.

## 2. Script inventory

| # | Script filename | Analysis area | Primary source |
|---:|---|---|---|
| 1 | `charged_site_performance_analysis.sql` | Site-level performance | `analytics.vw_charged_site_performance` |
| 2 | `site_energy_concentration.sql` | Energy concentration | `analytics.vw_charged_site_performance` |
| 3 | `charger_count_energy_relationship.sql` | Infrastructure and energy relationship | `analytics.vw_charged_site_performance` |
| 4 | `site_energy_duration_analysis.sql` | Energy and duration relationship | `charged.hourly_operations`, `analytics.vw_charged_site_performance` |
| 5 | `site_metadata_reconciliation.sql` | Metadata reconciliation | `analytics.vw_charged_site_performance` |
| 6 | `zero_activity_site_analysis.sql` | Zero-activity sites | `charged.sites`, `charged.hourly_operations`, `charged.chargers` |
| 7 | `charged_temporal_analysis.sql` | Temporal patterns | `charged.hourly_operations` |
| 8 | `charged_weather_analysis.sql` | Weather associations | `analytics.vw_charged_weather_impact` |
| 9 | `charged_spatial_analysis.sql` | Spatial intelligence | `analytics.vw_charged_spatial_intelligence`, `charged.site_distances` |

## 3. Analytical responsibilities

### 3.1 Site-level operational analysis

| Script | PostgreSQL responsibilities | Python responsibilities |
|---|---|---|
| Site performance | Extract site-level metrics, rank sites, summarize performance | Statistical interpretation and visualization |
| Energy concentration | Rank sites, calculate energy shares and cumulative contributions | Gini coefficient and additional distribution analysis |
| Charger count relationship | Extract charger counts and site-level energy | Pearson/Spearman correlation, OLS, log-log regression, sensitivity analysis |
| Energy-duration relationship | Extract observations, aggregate energy and duration, calculate ratios | Statistical diagnostics and additional relationship analysis |
| Metadata reconciliation | Compare metadata totals with operational aggregates, calculate differences and ratios | Correlation analysis and interpretation |
| Zero-activity sites | Identify sites with zero aggregate energy and duration, inspect charger counts and temporal coverage | Contextual interpretation and reporting |

### 3.2 Temporal analysis

| Script | PostgreSQL responsibilities | Python responsibilities |
|---|---|---|
| `charged_temporal_analysis.sql` | Extract hourly, weekday, monthly, and daily operational patterns | Further statistical analysis, visualization, and interpretation |

Temporal analysis uses Los Angeles local time (`America/Los_Angeles`). It describes the April–September 2023 observation period.

### 3.3 Weather analysis

| Script | PostgreSQL responsibilities | Python responsibilities |
|---|---|---|
| `charged_weather_analysis.sql` | Extract the weather-operation dataset and descriptive groupings | Correlation, OLS, fixed effects, HAC inference, Wald tests, and residual diagnostics |

Weather analysis uses network-level hourly operational aggregates matched to hourly weather observations. The statistical modelling and inference are performed in Python.

### 3.4 Spatial analysis

| Script | PostgreSQL responsibilities | Python responsibilities |
|---|---|---|
| `charged_spatial_analysis.sql` | Extract site-level spatial variables, nearest-neighbor information, and distance data | Distance calculations, projection, KNN weights, Moran's I, permutation tests, and FDR correction |

Spatial inference is performed in Python. SQL prepares the source data rather than replacing the spatial-statistical workflow.

## 4. Main analytical sources

The nine scripts use the following existing database objects:

### Source tables

| Table | Analytical role |
|---|---|
| `charged.sites` | Site master attributes and metadata |
| `charged.chargers` | Registered charger records |
| `charged.hourly_operations` | Site-level hourly energy, duration, and price observations |
| `charged.weather_hourly` | Hourly weather measurements |
| `charged.site_distances` | Pairwise site distances |

### Analytical views

| View | Analytical role |
|---|---|
| `analytics.vw_charged_site_performance` | Site-level infrastructure and operational performance |
| `analytics.vw_charged_temporal_patterns` | Aggregated temporal patterns |
| `analytics.vw_charged_weather_impact` | Weather and network-level hourly operational dataset |
| `analytics.vw_charged_spatial_intelligence` | Site-level spatial and performance indicators |

These views were established during the earlier database engineering work. The nine analysis scripts query existing objects; they do not recreate the analytical views.

## 5. Key analytical findings referenced by the scripts

| Finding | Historical result |
|---|---:|
| Virtual sites | 229 |
| Registered chargers in later database validation | 506 |
| Hourly operational observations | 1,005,768 |
| Unique hourly timestamps | 4,392 |
| Observation period | April–September 2023 |
| Total observed energy | 7,164,856.795 kWh |
| Total accumulated duration | 1,031,101.565 hours |
| Top-five site energy contribution | 18.32% |
| Top-ten site energy contribution | 27.44% |
| Top-twenty site energy contribution | 38.77% |
| Site-level energy Gini coefficient | 0.5217 |
| Zero-energy and zero-duration sites | 5 |
| Energy-duration Pearson correlation | 0.9592 |
| Charger-count and energy Pearson correlation | 0.4417 |
| Charger-count and energy Spearman correlation | 0.7481 |

**Historical discrepancy:** Earlier EDA reported 450 chargers, while later database validation reported 506. This register preserves both historical records and does not resolve the discrepancy.

## 6. Analytical interpretation constraints

The following limitations apply across the CHARGED SQL analysis:

1. The 229 sites are DBSCAN-generated virtual sites and should not automatically be treated as independently verified physical charging stations.
2. `volume_kwh` measures energy consumption, not charging-session counts.
3. `duration_hours` measures accumulated charging duration, not charger occupancy.
4. Energy per registered charger is not a direct utilization measure.
5. Site metadata totals and hourly operational aggregates must remain separate.
6. Energy-duration ratios are aggregate kWh/hour measures, not rated or instantaneous charger power.
7. Zero recorded activity does not establish equipment failure, site closure, or lack of customer demand.
8. Temporal findings describe the available six-month observation period and should not be generalized to a full year.
9. Weather relationships are observational and do not establish causation.
10. Spatial results depend on the selected distance and spatial-weights methodology.
11. Correlation does not establish causality.

## 7. Recovery and documentation status

| Item | Status |
|---|---|
| Six operational analysis scripts | Reconstructed and documented |
| Temporal analysis script | Reconstructed and documented |
| Weather analysis script | Reconstructed and documented |
| Spatial analysis script | Reconstructed and documented |
| Historical findings | Recovered from project records |
| Original pgAdmin query files | Not recovered |
| SQL re-execution during recovery | Not performed |
| Python statistical analysis | Previously performed and documented |

## 8. Recommended repository organization

```text
sql/
├── analytics/
├── database/
├── infrastructure/
├── operations/
└── statistical_analysis/
    ├── charged_site_performance_analysis.sql
    ├── site_energy_concentration.sql
    ├── charger_count_energy_relationship.sql
    ├── site_energy_duration_analysis.sql
    ├── site_metadata_reconciliation.sql
    ├── zero_activity_site_analysis.sql
    ├── charged_temporal_analysis.sql
    ├── charged_weather_analysis.sql
    └── charged_spatial_analysis.sql

docs/
└── charged_sql_analysis_register.md
```

**Documentation principle:** SQL scripts document database-level extraction, aggregation, and preparation. Python notebooks document statistical modelling, inference, diagnostics, and visual analysis. Historical results should remain traceable to their original analytical records.