# Power BI Data Model

## Purpose
Power BI semantic model for the AFDC and CHARGED analytical domains. The domains remain separate.

## Connection
- PostgreSQL source; Import mode.
- Imported all seven `analytics` views:
  - AFDC: `vw_afdc_annual_inventory`, `vw_afdc_state_inventory`, `vw_afdc_station_details`
  - CHARGED: `vw_charged_site_performance`, `vw_charged_temporal_patterns`, `vw_charged_weather_impact`, `vw_charged_spatial_intelligence`
- Automatically generated relationships were removed before deliberate relationships were created.

## Dimensions

### DimYear
Contains 2020–2026. Active one-to-many, single-direction relationships to `snapshot_year` in all three AFDC views.

### DimSite
Contains 229 site IDs, constructed from the union of site IDs in the CHARGED site-performance and spatial-intelligence views. Both directions of set-difference validation returned zero mismatches after IDs were compared as text.
- `DimSite[site_id]` to `vw_charged_site_performance[site_id]`: active 1:1, Both.
- `DimSite[site_id]` to `vw_charged_spatial_intelligence[site_id]`: active 1:1, Both.

### DimDate
Calendar dimension from April 1 to September 30, 2023. Includes Year, Month Number, Month, Quarter, Weekday Number, and Weekday.
- Month sorted by Month Number.
- Marked as date table using `[Date]`.
- Active 1:* single-direction relationship to `vw_charged_weather_impact[local_date]`.

## Intentional disconnection
`vw_charged_temporal_patterns` remains disconnected because `period_key` represents different grains (hourly, weekly, monthly). Filter `temporal_grain` explicitly. Never sum the same underlying data across grains.

## Relationship summary

| Dimension | View | Cardinality | Filter direction | Status |
|---|---|---|---|---|
| DimYear | AFDC annual inventory | 1:* | Single | Active |
| DimYear | AFDC state inventory | 1:* | Single | Active |
| DimYear | AFDC station details | 1:* | Single | Active |
| DimSite | CHARGED site performance | 1:1 | Both | Active |
| DimSite | CHARGED spatial intelligence | 1:1 | Both | Active |
| DimDate | CHARGED weather impact | 1:* | Single | Active |
| — | CHARGED temporal patterns | Disconnected | — | Intentional |

## Modelling decisions and caveats
- Do not sum AFDC annual snapshots across years as unique stations/equipment.
- EVSE counts and category reporting counts are different metrics; reporting counts may overlap by station.
- For station-level data-quality flags, use `vw_afdc_station_details[snapshot_year]` in the tested station-level visuals; using DimYear produced an incorrect filter context.
- The 18 2026 electric-fuel records with blank EVSE counts are missing equipment information, not confirmed zero-equipment stations.
- CHARGED hourly operations are aggregated site-hour observations, not individual transactions.
- The 229 CHARGED sites are DBSCAN-generated virtual sites, not necessarily independently verified physical stations.
- Energy per registered charger is not actual charger utilization.
- Weather associations are observational, not causal.
- The arithmetic average wind direction is not a circular mean.
- Weather units must be confirmed from authoritative source metadata before dashboard labelling.
