## 1. Annual EV Charging Infrastructure Inventory Trends

**Period:** 2020–2026

The AFDC annual snapshots show that recorded EV charging station inventory increased from 27,409 records in 2020 to 84,538 in 2026, representing an overall increase of 208.43%.

Key findings:

- Recorded inventory increased in every annual snapshot.
- The largest year-over-year increase occurred in 2022, with 18,517 additional records (+58.06%).
- The smallest year-over-year increase occurred in 2026, with 3,854 additional records (+4.78%).
- The 2026 snapshot contained approximately 3.08 times the number of station records recorded in 2020.

**Interpretation limitation:** These figures represent changes in recorded AFDC inventory. They should not be interpreted as confirmed physical station construction or closure because changes in reporting coverage, record maintenance, and source data may also influence annual counts.


## 2. Geographic Distribution of EV Charging Infrastructure

**Snapshot:** 2026

The 2026 AFDC snapshot contains 84,538 station records. California leads the state-level inventory with 20,356 records (24.08%), followed by New York (6.48%), Florida (5.39%), Massachusetts (5.11%), and Texas (4.90%).

Key findings:

- California accounts for 24.08% of the recorded national inventory, approximately 3.72 times New York's inventory.
- The five leading states collectively account for 45.96% of all recorded station inventory.
- The geographic distribution is substantially concentrated in California relative to other states.
- All 84,538 records have populated state codes, resulting in 0% missing state codes.

**Interpretation limitation:** The analysis describes the geographic distribution of recorded station inventory. It does not establish the causes of geographic concentration or measure infrastructure availability relative to population, EV ownership, or geographic area.


## 3. EVSE Equipment Distribution and Reporting Completeness

**Snapshot:** 2026

The 2026 AFDC snapshot contains 84,538 station records. Level 2 has the highest equipment reporting coverage, with 70,597 records (83.51%) reporting positive equipment counts. DC Fast equipment is reported in 15,002 records (17.75%), while Level 1 is reported in only 688 records (0.81%).

Reported EVSE quantities:

- Level 1: 3,024 ports
- Level 2: 198,419 ports
- DC Fast: 70,340 ports

Data-quality findings:

- Level 1 has 83,850 missing records (99.19%).
- Level 2 has 13,941 missing records (16.49%).
- DC Fast has 69,536 missing records (82.25%).
- No explicit zero or negative equipment counts were found.

**Interpretation limitation:** Missing equipment counts cannot be interpreted as zero. Reported EVSE quantities and station-record coverage should be interpreted in the context of substantial differences in reporting completeness across charging levels.


## 4. EV Charging Equipment Profile Composition

**Snapshot:** 2026

The 2026 AFDC snapshot contains 84,538 station records classified into eight mutually exclusive equipment profiles based on reported EVSE counts.

Key findings:

- Level 2-only infrastructure is the dominant profile, with 68,835 records (81.42%).
- DC Fast-only infrastructure accounts for 13,421 records (15.88%).
- Level 2 and DC Fast coexist in 1,576 records (1.86%), excluding records reporting all three charging levels.
- Only two records report all three equipment levels.
- Eighteen records (0.02%) have no reported equipment counts across all three charging levels.

**Interpretation limitation:** Equipment profiles are derived from non-NULL EVSE counts. Missing values are not interpreted as zero, and the profiles describe reported equipment composition rather than actual equipment availability or utilization.



## 5. EV Charging Connector Prevalence

**Snapshot:** 2026

J1772 is the most prevalent connector type, appearing in 67,122 station records (79.40%). J1772COMBO follows at 14.20%, TESLA at 11.19%, and CHADEMO at 7.32%.

Other connector types, including NEMA1450, NEMA520, NEMA515, and J3271, have substantially lower recorded prevalence.

**Interpretation limitation:** Connector prevalence measures the proportion of station records containing each connector type. Multiple connector types can be associated with one station record, so percentages are not mutually exclusive and should not be summed as a distribution of total connectors. These figures do not represent physical connector-port quantities or utilization.



## 6. Year-over-Year Station Record Retention

**Period:** 2020–2026

The AFDC snapshot comparison shows varying levels of station-record retention across consecutive years.

Key findings:

- Retention increased from 75.77% in 2020–21 to a peak of 93.47% in 2023–24.
- Retention remained relatively high at 92.28% in 2024–25.
- Retention declined to 83.29% in 2025–26.
- Disappeared IDs increased from 5,357 in 2024–25 to 13,483 in 2025–26.
- Newly recorded IDs reached 17,337 in 2025–26, but the net inventory increase was only 3,854.

**Interpretation limitation:** Retention, newly recorded IDs, and disappeared IDs measure changes in source records. They do not independently establish physical station construction, closure, or changes in operational availability. The 2025–26 decline in retention warrants further investigation, but its cause cannot be determined from ID comparisons alone.



## 7. Hourly Energy Consumption Patterns

**Period:** April–September 2023
**Geography:** Los Angeles, California
**Observations:** 229 sites across 183 days

The hourly analysis reveals a pronounced daily energy-volume pattern.

Key findings:

- Peak average energy occurs at 02:00, reaching 9.62 kWh per site-hour observation.
- Minimum average energy occurs at 18:00, at 5.03 kWh.
- Average energy declines through much of the daytime before increasing again during the late evening.
- The difference between the peak and minimum hourly averages is approximately 47.7%.
- Each hour contains 41,907 observations, providing balanced hourly coverage across the dataset.

**Interpretation limitation:** These results describe aggregate recorded energy volume by local clock hour. They do not directly measure charging-session counts, charger occupancy, or utilization.


## 8. Weekday Energy Consumption Patterns

**Period:** April–September 2023
**Geography:** Los Angeles, California

The weekday analysis shows differences in average daily recorded energy volume across the seven days of the week.

Key findings:

- Wednesday has the highest average daily energy at 40,099.81 kWh.
- Sunday has the lowest average daily energy at 36,719.16 kWh.
- Sunday's average is approximately 9.20% lower than Wednesday's.
- Tuesday through Saturday have relatively similar average daily energy volumes.
- Saturday has the highest cumulative energy total because it has 27 observed days, compared with 26 for the other weekdays.

**Interpretation limitation:** These results describe aggregate daily energy patterns by weekday. They do not establish causal explanations for differences in energy volume.



## 9. Monthly Energy Consumption Trends

**Period:** April–September 2023
**Geography:** Los Angeles, California

The monthly analysis reveals variations in average daily recorded energy volume across the six-month observation period.

Key findings:

- May recorded the highest average daily energy at 43,971.94 kWh.
- August recorded the lowest average daily energy at 33,673.52 kWh.
- Average daily energy declined by approximately 23.42% between May and August.
- Energy volume declined for three consecutive months from May through August.
- September showed a recovery of approximately 17.67% compared with August, reaching 39,623.43 kWh per day.

**Metric clarification:** These figures represent average daily energy across all 229 sites. Earlier EDA figures expressed average hourly network-wide energy, which is equivalent to the daily totals divided by 24.

**Interpretation limitation:** These are descriptive temporal patterns. The analysis does not establish the causes of monthly energy fluctuations.



## 10. Site-Level Energy Contribution and Concentration

**Period:** April–September 2023
**Geography:** Los Angeles, California
**Sites:** 229

The site-level analysis reveals a concentration of recorded energy volume among a relatively small number of sites.

Key findings:

- Site 33 is the largest contributor, recording 623,872.47 kWh (8.71% of network energy).
- The top five sites contribute 18.32% of total recorded energy.
- The top ten sites contribute 27.44%.
- The top twenty sites contribute 38.77%.
- The top twenty sites represent approximately 8.73% of all 229 dataset sites.

Total recorded network energy is 7,164,856.80 kWh.

**Interpretation limitation:** Energy concentration describes the distribution of recorded kWh across dataset sites. The sites are DBSCAN-generated virtual sites and should not automatically be interpreted as independently verified physical charging stations. Concentration does not establish the causes of differences in energy contribution.



## 11. Charger Infrastructure and Energy Relationships

**Period:** April–September 2023
**Geography:** Los Angeles, California
**Sites:** 229

The analysis examined the relationship between the number of chargers at each site and its recorded energy contribution.

| Relationship | Pearson | Spearman |
|---|---:|---:|
| Charger count vs. total energy | 0.4417 | 0.7481 |
| Charger count vs. energy per charger | -0.0266 | Not calculated |

Key findings:

- Charger count has a moderate positive linear association with total site energy (Pearson = 0.4417).
- The stronger Spearman correlation (0.7481) indicates a strong positive monotonic association between charger count and total energy ranking.
- Charger count has virtually no linear association with the derived energy-per-charger measure (Pearson = -0.0266).

The difference between Pearson and Spearman suggests that charger count is more consistently associated with relative energy rankings than with proportional changes in absolute energy volume.

**Interpretation limitations:** These correlations describe associations rather than causal effects. Energy per charger is calculated by dividing accumulated site energy by charger count; it is not a direct measure of charger utilization or individual charger performance.



## 12. Energy and Charging Duration Relationship

**Period:** April–September 2023
**Geography:** Los Angeles, California
**Observations:** 1,005,768

The analysis examined the statistical relationship between recorded energy volume (`volume_kwh`) and accumulated charging duration (`duration_hours`).

| Metric | Result |
|---|---:|
| Pearson correlation | 0.9592 |
| Spearman correlation | 0.9814 |
| Average energy per observation | 7.1238 kWh |
| Average duration per observation | 1.0252 hours |
| Aggregate energy per duration hour | 6.9487 kWh/hour |

Key findings:

- Pearson correlation of 0.9592 indicates a very strong positive linear association between energy and duration.
- Spearman correlation of 0.9814 indicates a very strong positive monotonic association.
- The results suggest that observations with greater recorded energy generally correspond to longer accumulated charging durations.

**Interpretation limitations:** Correlation does not establish causality. Accumulated charging duration should not be interpreted as charger occupancy, and the aggregate energy-per-duration-hour ratio is not a rated charger power measurement.

**Data reconciliation:** PostgreSQL and Python produced matching Pearson correlations of 0.9592 across all 1,005,768 observations, with no missing values in either variable. The earlier EDA value of 0.9707 was superseded by this verified result.



## 13. Weather and Network Energy Analysis

**Period:** April–September 2023
**Geography:** Los Angeles, California
**Hourly observations:** 4,392

Weather observations were joined to hourly network energy after confirming complete timestamp alignment. All 229 sites were represented in each hourly observation.

### Temperature

- Pearson correlation: -0.5240
- Spearman correlation: -0.5294

Temperature exhibits a moderate negative association with hourly network energy. Higher temperatures tend to coincide with lower recorded network energy.

### Precipitation

- Pearson correlation: -0.0426
- Spearman correlation: 0.0288

Precipitation amount exhibits virtually no overall correlation with hourly network energy.

A comparison of hours with positive and zero recorded precipitation produced:

| Metric | Positive precipitation | Zero precipitation |
|---|---:|---:|
| Observations | 71 | 4,321 |
| Average energy (kWh) | 1,751.18 | 1,629.37 |
| Median energy (kWh) | 1,804.19 | 1,641.03 |

The positive-precipitation group has higher average and median energy, but represents only 1.62% of observations. This imbalance limits the reliability of the group comparison.

**Interpretation limitations:** These are descriptive associations and do not establish causal relationships. Weather effects may also be influenced by time of day, weekday patterns, and seasonal variation. The precipitation-type field was excluded from categorical analysis because 98.38% of its observations are missing.



## 14. Weather Condition and Network Energy Comparison

**Period:** April–September 2023
**Hourly observations:** 4,392

Average network energy varied across the five recorded weather condition codes.

| Condition code | Observations | Average energy (kWh) |
|---:|---:|---:|
| 0 | 2,368 | 1,535.97 |
| 1 | 1,417 | 1,771.74 |
| 2 | 536 | 1,665.63 |
| 5 | 67 | 1,737.57 |
| 6 | 4 | 1,979.10 |

Key observations:

- Condition 1 recorded the highest average energy among the categories with substantial observations (1,771.74 kWh).
- Condition 0 recorded the lowest average energy (1,535.97 kWh).
- Condition 6 had the highest numerical average, but only four observations, making the comparison unreliable.
- Energy measurements showed considerable variation within each category.

**Interpretation limitations:** The numerical condition codes have not yet been mapped to descriptive weather labels. These results are descriptive comparisons, not evidence of weather-related causation. The small sample size for condition 6 limits its interpretability.


### 15. Geographic Analysis — Nearest-Neighbor Distance

**Geography:** Los Angeles, California
**Sites:** 229

Nearest-neighbor distances were calculated by finding the minimum non-zero pairwise distance for each site.

| Metric | Result |
|---|---:|
| Mean nearest-neighbor distance | 0.9562 km |
| Median nearest-neighbor distance | 0.6343 km |
| Minimum | 0.0820 km |
| Maximum | 7.0475 km |
| Standard deviation | 0.9558 km |

Key findings:

- The mean nearest-neighbor distance exceeds the median, suggesting a right-skewed distribution.
- The closest pair of sites is approximately 82 metres apart.
- The maximum nearest-neighbor distance is approximately 7.05 km.
- All 229 sites have a valid nearest-neighbor distance.

**Interpretation limitations:** Distances represent geodesic distances from the dataset's distance matrix, not road distances or driving times. The 229 sites are DBSCAN-generated virtual sites and should not automatically be interpreted as independently verified physical charging stations.

**Python and SQL reconciliation:** PostgreSQL results closely match the earlier Python EDA results.



#### Nearest-Neighbor Distance Distribution

The nearest-neighbor distance distribution indicates substantial variation in geographic proximity among the 229 dataset sites.

| Statistic | Distance (km) |
|---|---:|
| Mean | 0.9562 |
| Median | 0.6343 |
| Standard deviation | 0.9558 |
| 25th percentile | 0.3343 |
| 75th percentile | 1.3252 |
| Minimum | 0.0820 |
| Maximum | 7.0475 |

Key findings:

- 138 sites (60.26%) have a nearest neighbor within approximately 0.779 km.
- 156 sites (68.12%) have a nearest neighbor within approximately 1.127 km.
- Four sites have nearest-neighbor distances above 4.261 km.
- The mean exceeds the median, indicating a right-skewed distribution.

**Interpretation limitations:** Nearest-neighbor distance describes geographic proximity between dataset-generated sites. It does not measure road accessibility, charging availability, service coverage, or actual travel distance.



#### Most Geographically Isolated Sites

The ten sites with the largest nearest-neighbor distances were identified using the pairwise distance matrix.

| Site ID | Nearest Neighbor | Distance (km) |
|---:|---:|---:|
| 89 | 150 | 7.0475 |
| 228 | 118 | 4.4407 |
| 195 | 178 | 4.1406 |
| 170 | 157 | 4.0901 |
| 28 | 1 | 3.8930 |
| 90 | 70 | 3.4912 |
| 22 | 191 | 3.3302 |
| 27 | 43 | 3.3224 |
| 116 | 138 | 3.2306 |
| 198 | 210 | 3.1594 |

Key findings:

- Site 89 has the largest nearest-neighbor distance at 7.0475 km, with Site 150 as its nearest neighbor.
- Site 228 is near the southern geographic boundary and has a nearest-neighbor distance of 4.4407 km.
- Sites 195 and 170 also have nearest-neighbor distances exceeding 4 km.
- Nearest-neighbor relationships are directed and are not necessarily reciprocal.

**Interpretation limitations:** These distances represent geographic proximity in the dataset, not road accessibility, travel time, or verified physical charging infrastructure. The sites are DBSCAN-generated virtual sites.
