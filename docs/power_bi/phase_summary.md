# Power BI Data Modelling & DAX — Completion Summary

## Objective
Prepare a reliable Power BI semantic model from the existing PostgreSQL analytical views, create dimensions and relationships, develop DAX measures, and reconcile important metrics.

## Completed
- Connected Power BI Desktop to PostgreSQL and imported all seven analytical views in Import mode.
- Removed automatic relationships and created deliberate relationships.
- Created `DimYear` (2020–2026), `DimSite` (229 sites), and `DimDate` (April–September 2023).
- Created AFDC one-to-many, single-direction relationships; CHARGED site-level one-to-one, bidirectional relationships; and a weather date one-to-many, single-direction relationship.
- Kept the multi-grain temporal-pattern view disconnected by design.
- Developed AFDC annual, state, and station-detail measures.
- Developed CHARGED site-performance, ranking, temporal, and weather measures.
- Reconciled core metrics against PostgreSQL and other analytical views.
- Validated all six monthly weather-record counts and September precipitation count.
- Corrected precipitation percentages to use 4,392 weather records as the denominator.
- Organized weather measures in the Power BI display folder `CHARGED - Weather Impact`.

## Key validated metrics
CHARGED:
- Energy: 7,164,856.795 kWh.
- Duration: 1,031,101.565 hours.
- Charging observations: 1,005,768.
- Weather records: 4,392.
- Rain observations: 71 (1.6166% of weather records).
- Non-precipitation records: 4,321 (98.3834%).
- No snowfall or snow-depth observations in source weather data.

AFDC:
- Annual station counts (2020–2026): 27,409; 31,895; 50,412; 57,798; 69,390; 80,684; 84,538.
- 2026 EVSE counts: Level 1 3,024; Level 2 198,419; DC Fast 70,340; total 271,783.
- 18 2026 electric-fuel records have blank EVSE count fields; they are not confirmed zero-equipment stations.

## Limitations and decisions
- AFDC and CHARGED remain separate analytical domains.
- Annual AFDC snapshots must not be summed across years as unique stations/equipment.
- Category reporting counts may overlap by station.
- Do not combine temporal totals across hourly, weekly, and monthly grains.
- The 229 CHARGED sites are DBSCAN-generated virtual sites.
- Weather relationships are observational, not causal.
- Weather units remain unconfirmed from authoritative source metadata.
- Arithmetic mean wind direction is not a circular mean.
- Missing EVSE counts must not be interpreted as zero.


## Phase 6 closure

The semantic model, dimensions, relationships, DAX measures, key metric reconciliations, date-filter checks, and weather-measure organization are complete.

The original analytical/model artifact is preserved at:
`powerbi/AFDC_CHARGED_Analytics.pbix`

## Phase 7 — Power BI Dashboard Development

### Objective

Develop an interactive four-page Power BI dashboard using the validated PostgreSQL analytical views and Phase 6 semantic model.

### Completed

- Created a separate dashboard PBIX artifact: `powerbi/AFDC_CHARGED_Dashboard.pbix`.
- Developed four report pages:
  1. AFDC - National Trends
  2. AFDC - State Distribution
  3. CHARGED - Network Performance
  4. CHARGED Temporal & Weather Analysis
- Implemented KPI cards, annual trends, equipment composition, geographic distribution, state rankings, site comparisons, temporal analysis, and weather association visuals.
- Configured slicers and visual interactions according to the analytical grain of each data source.
- Added Page navigator controls to all four pages.
- Validated the displayed KPI values against previously reconciled analytical results.
- Tested page navigation and cross-visual filtering.
- Completed page-by-page dashboard review and validation.

### Key dashboard outputs

**AFDC**
- 2026 station inventory: 84,538.
- 2026 year-over-year growth: 4.78%.
- 2026 net new stations: 3,854.
- California inventory: 20,356 stations, approximately 24.08% of the state-coded inventory.
- 2026 EVSE composition: Level 1 1.11%, Level 2 73.01%, DC Fast 25.88%.

**CHARGED**
- Total observed energy: 7,164,856.795 kWh.
- Total observed duration: 1,031,101.565 hours.
- Total sites: 229; active sites: 224; zero-activity sites: 5.
- Top 10 sites account for 27.44% of total network energy.
- Average daily network energy: 39,152.22 kWh.
- Observation period: April–September 2023.

### Documentation

Dashboard design, page architecture, visuals, KPI definitions, interactions, analytical safeguards, and validation results are documented in:

`docs/power_bi/dashboard_design_specification.md`

### Phase 7 closure

Dashboard construction, page navigation, visual interactions, and report-level validation are complete.

The dashboard artifact and documentation must still be reviewed, staged, committed, and pushed before repository publication can be claimed.

## Limitations and decisions

- AFDC and CHARGED remain separate analytical domains.
- Annual AFDC snapshots must not be summed across years as unique stations or equipment.
- Category reporting counts may overlap by station.
- Temporal totals across hourly, weekly, and monthly grains must not be combined.
- The 229 CHARGED sites are DBSCAN-generated virtual sites.
- Weather relationships are observational, not causal.
- Weather units remain unconfirmed from authoritative source metadata.
- Arithmetic mean wind direction is not a circular mean.
- Missing EVSE counts must not be interpreted as zero.
- Energy per registered charger is not a direct utilization measure.
- Spatial proximity does not establish accessibility, unmet demand, or underserved status.

## Next

Proceed to **Phase 8 — Business Insights & Recommendations**.

Translate validated analytical results into evidence-based findings and operational recommendations. Distinguish observed results, interpretation, recommendations, and limitations.