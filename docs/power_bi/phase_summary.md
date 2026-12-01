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

## Closure items
The core model, dimensions, relationships, DAX measures, key reconciliations, date-filter checks, and weather-measure organization are complete. Confirm the PBIX save location/name and repository inclusion before claiming the Power BI artifact is published.

## Next
Proceed to Power BI Dashboard Development: design report pages around validated analytical questions, build KPI/trend/geographic/site-comparison visuals, add appropriate slicers and interactions, and validate report interpretation.
