# Exploratory Data Analysis Findings

**Project:** EV Charging Infrastructure & Operational Intelligence\
**Phase:** 2 --- Exploratory Data Analysis\
**Status:** AFDC EDA and CHARGED operational/spatial EDA complete.
Predictive-modelling feasibility remains a planned follow-on task.

## 1. Executive Summary

This phase examined two independent data domains:

1.  **AFDC:** Seven annual US EV charging-station inventory snapshots
    dated January 20, 2020--2026.
2.  **CHARGED:** Hourly Los Angeles operational data for 229
    DBSCAN-generated virtual sites from April 1 to September 30, 2023.

AFDC recorded inventory increased from 27,409 records in 2020 to 84,538
in 2026 (+57,129; +208.43%; 3.08×). The 2025--2026 comparison showed
substantial station-ID turnover, which must not be interpreted as
verified physical construction or closure.

CHARGED operational data showed recurring hourly, weekly, and monthly
variation. Energy contribution was uneven across virtual sites. Global
and local spatial tests did not identify statistically significant
spatial autocorrelation under the selected eight-nearest-neighbor
geodesic weights. Charger count, charger density, and recorded site area
each had positive pairwise associations with observed energy; charger
count had the strongest of the three.

These are exploratory findings. They do not establish causality,
physical station construction/closure, charger occupancy, or independent
effects of infrastructure variables.

## 2. Scope and Interpretation Constraints

### 2.1 AFDC

Seven annual snapshots, 2020--2026, each containing 76 columns.

-   Snapshot differences describe changes in recorded inventory, not
    verified physical construction, removal, or closure.
-   Equipment counts are EVSE ports, not station counts.
-   Missing equipment counts are not zero.
-   Connector prevalence is the share of station records reporting a
    connector type; it is not a count of physical connector ports or
    usage.
-   Connector percentages are non-mutually exclusive.

### 2.2 CHARGED

The standard Los Angeles (`LOA`) dataset was used, not
`LOA_remove_zero`. Four operational matrices contain 4,392 hourly
observations across 229 virtual sites. The dataset also includes site,
charger, distance, weather, POI, and info files.

-   The 229 sites are DBSCAN-generated virtual sites, not necessarily
    physical charging stations.
-   `volume` is energy in kWh, not charging sessions.
-   `duration` is accumulated charging duration in hours, not charger
    occupancy.
-   The operational matrices are hourly aggregates derived from
    five-minute observations and have already undergone source-level
    processing.
-   Timestamps represent Los Angeles local time but are timezone-naive
    in the CSVs. Timezone assignment is deferred to Phase 3.
-   AFDC and CHARGED have different geographic scopes and granularities
    and no verified common station IDs. They must not be joined at
    station level.

# 3. AFDC Exploratory Data Analysis

## 3.1 Inventory Growth

    Year   Station records
  ------ -----------------
    2020            27,409
    2021            31,895
    2022            50,412
    2023            57,798
    2024            69,390
    2025            80,684
    2026            84,538

The recorded inventory increased by 57,129 records from 2020 to 2026
(+208.43%, or 3.08×). The largest annual increase was 2021--2022: 18,517
(+58.06%). The smallest was 2025--2026: 3,854 (+4.78%). These are
recorded inventory changes, not verified physical deployment rates.

## 3.2 Geographic Distribution in 2026

  State             Records    Share
  --------------- --------- --------
  California         20,356   24.08%
  New York            5,474    6.48%
  Florida             4,560    5.39%
  Massachusetts       4,319    5.11%
  Texas               4,142    4.90%

The five states represented 48.34% of 2026 records.

## 3.3 Station-ID Turnover: 2025--2026

  Result                IDs
  ---------------- --------
  New in 2026        17,337
  Absent in 2026     13,483
  Retained           67,201
  Net increase        3,854

Approximately 16.71% of 2025 IDs were absent in 2026. The substantial
turnover does not prove that new IDs represent new construction or
absent IDs represent physical closures.

## 3.4 Status and Access

The temporarily unavailable (`T`) share was below 0.3% in 2020--2022,
rose to approximately 6.63--7.03% in 2023--2025, and declined to 2.04%
in 2026. In 2026, public access represented 93.39% and private access
6.61%. Access Code was used as the preferred public/private indicator.

## 3.5 Equipment Count Reporting

2026 reporting coverage: - Level 1: 0.81%. - Level 2: 83.51%. - DC Fast:
17.75%.

Reported totals increased from 2020 to 2026 by approximately 9.4% for
Level 1, 179% for Level 2, and 447.4% for DC Fast. Changes in reporting
coverage confound these comparisons. Counts are EVSE ports, and missing
values were not treated as zero.

## 3.6 Connector Prevalence

  Connector      2026 station-record prevalence
  ------------ --------------------------------
  J1772                                  79.40%
  J1772COMBO                             14.20%
  Tesla                                  11.19%
  CHAdeMO                                 7.32%

NEMA 14-50 prevalence increased from 157 records in 2025 to 1,013 in
2026. The 2026 total comprised 150 retained IDs continuing to report it,
11 retained IDs newly reporting it, and 852 new IDs reporting it. These
are reporting changes, not verified physical installations.

## 3.7 Missingness and Geographic Quality

In 2026, pricing was 88.35% missing, facility type 74.02%, and owner
type 72.77%. ChargePoint represented 52.87% of records. Geographic
validation identified four strong anomalies, three borderline cases, and
coordinate duplicates affecting 2,912 records (3.44%). Missingness and
geographic quality must be considered in downstream work.

# 4. CHARGED EDA --- Operational Findings

## 4.1 Structural and Temporal Validation

Each of `volume`, `duration`, `e_price`, and `s_price` contained 4,392
rows × 229 sites. Weather contained 4,392 × 19. The operational matrices
covered April 1, 2023 00:00 through September 30, 2023 23:00, with 4,392
unique continuous hourly timestamps, no duplicates or missing
timestamps, and identical timestamp/site sets.

There were 229 site IDs and 506 unique chargers. No orphan chargers were
found, and charger counts reconciled exactly to `sites.csv` for all
sites. The 229 × 229 distance matrix was symmetric, had a zero diagonal
and no missing values; maximum geodesic distance was approximately
67.146 km.

Weather `preciptype` was missing in 4,321/4,392 observations (98.38%).
The 71 observed values were all `rain`; missing values were not
interpreted as no precipitation.

`info.csv` had eight headers but nine values. The intended nine-field
schema was identified and should be assigned during ingestion, without
modifying the raw file.

## 4.2 Numerical Distributions

Each operational matrix had 1,005,768 site-hour observations.

  Variable              Missing               Zero           Positive   Negative
  ------------------- --------- ------------------ ------------------ ----------
  Volume                      0   219,676 (21.84%)   786,092 (78.16%)          0
  Duration                    0   219,670 (21.84%)   786,098 (78.16%)          0
  Electricity price           0   988,200 (98.25%)     17,568 (1.75%)          0
  Service price               0   1,005,768 (100%)                  0          0

Volume and duration were strongly right-skewed.

    Positive-only percentile   Volume (kWh)   Duration (hours)
  -------------------------- -------------- ------------------
                        50th         5.4776             0.8233
                        75th        10.4500             1.5208
                        90th        19.8000             2.7500
                        95th        30.6167             4.0825
                        99th        63.0500             8.2910
                     Maximum          191.4               29.0

The upper tail rises sharply between the 99th and 99.5th percentiles;
these values were not automatically classified as errors.

Positive electricity prices were \$0.30 (13,176 observations; 75% of
positive prices) and \$0.40 (4,392; 25%). All service-price matrix
values were zero; this does not establish that every service was free.

## 4.3 Volume--Duration Zero Alignment

  Pattern                           Observations      Share
  ------------------------------- -------------- ----------
  Both zero                              219,670   21.8410%
  Volume zero, duration nonzero                6    0.0006%
  Volume nonzero, duration zero                0         0%
  Neither zero                           786,092   78.1584%

All six mismatches occurred at Site 138: 2023-05-19 12:00; 2023-06-25
05:00 and 06:00; and 2023-07-10 09:00, 10:00, and 11:00. Each had
positive duration and zero energy. No cause was established. Preserve
and flag these records for Phase 3.

## 4.4 Hour-of-Day Patterns

Mean aggregate energy peaked at 02:00 (2,203.52 kWh) and reached its
minimum at 18:00 (1,152.47 kWh), a peak-to-trough decline of
approximately 47.7%.

Mean aggregate duration followed a similar pattern: 319.90 accumulated
hours at 02:00 and 166.44 at 18:00, a decline of approximately 48.0%.
Both declined through the day and increased in the evening. This is
descriptive and does not establish a causal mechanism.

## 4.5 Day-of-Week Patterns

Wednesday had the highest mean aggregate energy (1,670.83 kWh per hour)
and duration (240.29 hours per hour). Sunday had the lowest: 1,529.96
kWh and 220.28 hours. Wednesday was approximately 9.2% higher than
Sunday for energy and 9.1% for duration. Tuesday--Saturday were
relatively consistent; Saturday was close to weekday averages. No formal
significance testing was conducted in this phase.

## 4.6 Monthly Patterns

  Month         Mean daily energy (kWh)   Mean daily duration (hours)
  ----------- ------------------------- -----------------------------
  April                        1,688.84                        244.19
  May                          1,832.16                        264.36
  June                         1,629.64                        235.02
  July                         1,585.80                        228.79
  August                       1,403.06                        202.75
  September                    1,650.98                        233.78

May had the highest mean daily activity and August the lowest. From May
to August, mean daily energy declined approximately 23.4% and duration
23.3%. September recovered relative to August: energy +17.7%, duration
+15.3%. Daily means support comparison across months of different
lengths.

## 4.7 Daily Totals

There were 183 daily observations.

  Metric                 Daily energy (kWh)
  -------------------- --------------------
  Mean                            39,152.22
  Median                          40,131.04
  Standard deviation               4,733.67
  Minimum                         27,322.22
  25th percentile                 35,642.39
  75th percentile                 42,832.13
  95th percentile                 45,707.06
  99th percentile                 47,247.24
  Maximum                         47,819.45

The maximum occurred May 20, 2023 (47,819.45 kWh; 6,842.56 accumulated
hours). The minimum occurred June 18 (27,322.22 kWh; 3,971.05 hours).
The maximum-to-minimum energy difference was approximately 42.9%. May
contained all five highest-energy days. These are not automatically
operational anomalies.

## 4.8 Site-Level Energy Contribution

The ten largest sites were:

    Site   Observed energy (kWh)   Share
  ------ ----------------------- -------
      33              623,872.47   8.71%
     135              207,992.42   2.90%
     158              181,595.36   2.53%
      51              150,496.52   2.10%
      64              148,659.53   2.07%
     201              145,494.10   2.03%
     217              143,261.25   2.00%
     211              140,618.87   1.96%
      11              118,228.85   1.65%
     213              105,787.68   1.48%

The top five contributed 18.32%, top ten 27.44%, and top twenty 38.77%.
The site-level energy Gini coefficient was 0.5217. The sites needed to
account for 50%, 75%, 90%, and 95% of energy were 35 (15.28%), 87
(37.99%), 144 (62.88%), and 175 (76.42%), respectively. These describe
inequality in recorded energy contribution, not access or service
quality.

Five sites had zero energy: 178, 128, 143, 156, and 155. Their causes
are unknown.

## 4.9 Metadata Reconciliation and Average Power

The sum of `sites.csv` metadata `total_volume` was 13,369,061.15 kWh,
compared with 7,164,856.80 kWh from the hourly `volume.csv` matrix.
Metadata total was approximately 1.87× the hourly total.

At site level, 224 metadata values exceeded observed hourly totals, five
were exact zero matches, and none was lower. Pearson correlation was
0.9915. Mean and median metadata-to-observed ratios were 1.914 and
1.885; range was 1.286--4.502. High correlation does not reconcile the
magnitude difference, and no single scale factor explains it. Use hourly
matrix-derived energy for hourly analysis; retain metadata totals
separately for Phase 3 investigation.

Observed aggregate energy divided by duration was calculated for 224
sites with nonzero duration: - Mean 7.497 kW; median 6.600 kW; maximum
56.224 kW. - This is an aggregate energy/duration ratio, not rated or
instantaneous power and not charger utilization.

Metadata `avg_power` and observed ratio had Pearson correlation 0.9691.
At a 1 kW tolerance, 217/229 sites (94.76%) were within tolerance; among
224 sites with nonzero duration, 217 (96.88%) were within tolerance.
Preserve discrepancies for data-quality review.

## 4.10 Charger Count and Energy

There were 450 chargers across 229 sites. Counts: 120 sites (52.40%) had
one charger; 50 (21.83%) had two; 170 (74.24%) had one or two; 209
(91.27%) had four or fewer.

Charger count correlated with observed energy at Pearson r = 0.4417 and
Spearman ρ = 0.7481. This is a moderate positive linear and strong
positive monotonic association, not evidence that adding chargers causes
energy consumption to increase. Energy per charger is observed energy
divided by charger count, not a direct utilization measure.

# 5. CHARGED EDA --- Spatial Findings

## 5.1 Geographic Distribution

All 229 virtual sites had coordinates; no duplicate coordinate pairs
were found. Longitude ranged from -118.65931 to -118.14512 and latitude
from 33.73919 to 34.28484. The distribution was uneven with visible
groupings. Administrative boundaries were not available, so no
neighborhood labels were assigned.

## 5.2 Nearest-Neighbor Distances

Geodesic nearest-neighbor distances (diagonal excluded):

  Statistic              Distance (km)
  -------------------- ---------------
  Mean                           0.956
  Standard deviation             0.956
  Minimum                        0.082
  25th percentile                0.334
  Median                         0.634
  75th percentile                1.325
  Maximum                        7.048

Closest pairs: 73--162 (0.082 km), 103--104 (0.085 km), and 58--59
(0.092 km). The IQR upper bound of 2.812 km identified 13 potential
spatial outliers (5.68%). These are unusual nearest-neighbor distances,
not confirmed data anomalies or access gaps. Site 89 was most isolated:
its nearest neighbor, Site 150, was 7.048 km away.

## 5.3 Global Moran's I --- Energy

A row-standardized eight-nearest-neighbor geodesic weights matrix was
used (229 sites, no islands, one connected component).

-   Moran's I: -0.0155.
-   Expected I: -0.0044.
-   Permutation p-value: 0.3440.
-   Z-score: -0.4769.
-   Permutations: 999.

There was insufficient evidence of global spatial autocorrelation in
observed energy under this weights specification.

## 5.4 Local Moran's I (LISA) --- Energy

Descriptive quadrant assignments: High-High 21; Low-High 59; Low-Low
102; High-Low 47. After Benjamini--Hochberg FDR correction across 229
tests, zero sites were significant at 0.05. The quadrant labels do not
establish significant local clusters or spatial outliers.

## 5.5 Global Moran's I --- Charger Counts

Using the same weights: - Moran's I: -0.0359. - Expected I: -0.0044. -
Permutation p-value: 0.1420. - Z-score: -1.0499. - Permutations: 999.

There was insufficient evidence of global spatial autocorrelation in
charger counts under this weights specification.

## 5.6 Bivariate Local Moran's I --- Charger Count and Neighboring Energy

Bivariate Local Moran's I examined focal-site charger count in relation
to neighboring-site energy. Descriptive assignments: Low-Low 107;
Low-High 63; High-Low 42; High-High 17. After FDR correction across 229
tests, zero sites were significant at 0.05. The analysis did not
establish significant localized spatial associations under the selected
weights.

## 5.7 Charger Density and Site Area

Charger density was calculated as charger count divided by recorded site
area. All 229 area values were present and positive. The physical unit
and interpretation of `area` were not verified; density is reported per
unspecified area unit.

Density: mean 0.000064; median 0.000035; standard deviation 0.000048;
minimum 0.000035; maximum 0.000330. Highest density was Site 170 (16
chargers; 0.000330), followed by Site 135 (13; 0.000317) and Site 51
(10; 0.000259).

Pairwise correlations with observed energy:

  Variable            Pearson r   Spearman ρ
  ----------------- ----------- ------------
  Charger count          0.4417       0.7481
  Charger density        0.4323       0.7179
  Site area              0.3962       0.6151

All six correlations were significant at p \< 0.001. Charger count had
the strongest pairwise association, followed by density and area.
Normalizing charger count by area did not strengthen the correlation.
These pairwise associations do not establish independent effects or
causality. Density is mathematically derived from count and area;
multivariable analysis would be required to distinguish their individual
contributions.

## 5.8 Sensitivity Analysis --- Site 33

Site 33 recorded 623,872.47 kWh, the largest site-level total.
Correlations using all 229 sites versus excluding Site 33:

  -----------------------------------------------------------------------
  Variable      Pearson full        Pearson  Spearman full       Spearman
                                 without 33                    without 33
  ----------- -------------- -------------- -------------- --------------
  Charger             0.4417         0.6785         0.7481         0.7465
  count

  Charger             0.4323         0.6849         0.7179         0.7166
  density

  Site area           0.3962         0.4819         0.6151         0.6109
  -----------------------------------------------------------------------

Excluding Site 33 increased all Pearson correlations, while Spearman
correlations changed very little. Site 33 materially influenced the
estimated linear relationships but had little influence on rank-based
monotonic relationships. It was retained in the primary analysis because
its extreme value was not established as erroneous; exclusion was only a
sensitivity diagnostic.

# 6. Data Quality Issues for Phase 3

  -----------------------------------------------------------------------
  Dataset                 Issue                   Planned treatment
  ----------------------- ----------------------- -----------------------
  AFDC                    Historical              Validate and document;
                          state/geographic        do not silently
                          anomalies               overwrite

  AFDC                    Duplicate coordinates   Investigate separately
                                                  from duplicate station
                                                  IDs

  AFDC                    High missingness in     Preserve missingness;
                          pricing, facility,      do not interpret as
                          owner, equipment fields zero

  CHARGED                 Timezone-naive          Assign
                          timestamps              `America/Los_Angeles`
                                                  during ingestion

  CHARGED                 `info.csv` header/value Apply intended
                          mismatch                nine-field schema
                                                  during ingestion

  CHARGED                 Six Site 138            Preserve, flag, and
                          volume-duration         investigate
                          mismatches

  CHARGED                 `sites.csv` total       Keep measures separate;
                          volume differs from     investigate
                          hourly matrix

  CHARGED                 Metadata vs observed    Preserve both and
                          average-power           document validation
                          discrepancies

  CHARGED                 `preciptype` 98.38%     Do not interpret
                          missing                 missing as no
                                                  precipitation

  CHARGED                 Area unit/meaning       Verify source
                          unverified              documentation before
                                                  assigning units
  -----------------------------------------------------------------------

# 7. Analytical Limitations

1.  AFDC snapshots describe recorded inventory, not verified physical
    deployment or closure.
2.  Changes in AFDC reporting coverage confound equipment-count
    comparisons.
3.  CHARGED virtual sites are DBSCAN-generated clusters, not verified
    physical stations.
4.  CHARGED volume measures energy, not sessions; duration is
    accumulated duration, not occupancy.
5.  CHARGED data are processed hourly aggregates, not raw transactions.
6.  Timestamps are timezone-naive despite representing Los Angeles local
    time.
7.  The area unit and interpretation were not verified; density uses
    unspecified area units.
8.  Spatial conclusions depend on the selected eight-nearest-neighbor
    geodesic row-standardized weights and observation period.
9.  No local Moran tests remained significant after FDR correction;
    quadrant labels are not confirmed clusters.
10. Correlations do not establish causality or independent effects.
11. Formal hypothesis testing and broader statistical modelling are
    reserved for Phase 5.

# 8. Phase 2 Conclusion and Handoff

Phase 2 established the principal descriptive patterns, structural
characteristics, and analytical limitations of the AFDC and CHARGED
datasets.

AFDC analysis documented growth in recorded US charging-station
inventory from 2020 to 2026, geographic concentration, snapshot
turnover, uneven reporting coverage, missingness, and geographic quality
concerns.

CHARGED analysis identified recurring temporal variation in aggregate
energy and accumulated duration, uneven energy contribution across
virtual sites, and positive pairwise associations between infrastructure
characteristics and observed energy. Charger count had the strongest
pairwise correlations among the examined infrastructure measures.
Spatial tests did not identify statistically significant global or local
clustering under the selected weights specification.

The EDA also identified data-quality and reconciliation issues requiring
investigation before downstream modelling and reporting.

**Phase 2 EDA findings are complete for AFDC and CHARGED operational and
spatial analysis.** Predictive-modelling feasibility for hourly energy
remains a planned follow-on task if retained in the project scope.

The next planned phase is **Phase 3 --- Data Quality, Cleaning & ETL
Preparation**. Raw data should remain preserved; transformations should
be reproducible; validation rules should be implemented; and the
identified issues should be investigated systematically.
