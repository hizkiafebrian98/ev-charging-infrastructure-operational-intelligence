# EV Charging Network Intelligence

## Business Insights

**Audience:** EV charging network operators and infrastructure planners\
**Evidence base:** AFDC inventory snapshots (2020--2026) and CHARGED
hourly operational observations (April--September 2023)

## 1. Purpose and analytical framing

This document translates the validated analytical findings into business
insights for two related but distinct decision contexts:

-   **Infrastructure planning:** national charging-station inventory,
    state-level distribution, and reported equipment composition from
    AFDC.
-   **Network operations:** site-level energy contribution, temporal
    variation, and exploratory spatial patterns from CHARGED.

AFDC and CHARGED represent different populations, geographies,
observation periods, and analytical purposes. They are complementary
evidence sources, not one integrated statistical population.

## 2. AFDC: National infrastructure and geographic distribution

### 2.1 National inventory has expanded substantially, while recorded growth has moderated

The AFDC inventory increased from **27,409 stations in 2020** to
**84,538 stations in 2026**, a net increase of **57,129 stations
(208.43%)**. The compound annual growth rate over the period is
approximately **20.65%**.

  Year     Stations   Net change   YoY growth
  ------ ---------- ------------ ------------
  2020       27,409          ---          ---
  2021       31,895        4,486       16.37%
  2022       50,412       18,517       58.06%
  2023       57,798        7,386       14.65%
  2024       69,390       11,592       20.06%
  2025       80,684       11,294       16.28%
  2026       84,538        3,854        4.78%

**Business insight:** Recorded infrastructure expanded considerably, but
the latest snapshot shows slower growth. Headline station counts are
therefore insufficient as a standalone measure of infrastructure
development.

**Planning implication:** Monitor both absolute inventory and growth
rates, and assess them alongside EV adoption, regional demand, charging
capacity, and accessibility.

**Limitation:** AFDC is a sequence of inventory snapshots. Reporting
coverage, station classification, and record completeness can affect
comparisons. Snapshot changes do not independently verify actual station
openings or closures. The 2026 growth rate describes recorded inventory
change, not a verified deployment rate.

### 2.2 Recorded infrastructure is geographically concentrated

In 2026, California had **20,356 stations**, approximately **24.08% of
the full national inventory of 84,538 stations**. The five largest
states accounted for **45.96%** of the inventory. The state-level Gini
coefficient was **0.5927**.

**Business insight:** National totals conceal substantial differences
between state-level markets. Infrastructure is concentrated in a
relatively small group of states.

**Planning implication:** Use state-level inventory for regional
benchmarking, then combine it with EV registrations, population, traffic
patterns, road networks, and accessibility measures before prioritizing
expansion.

**Limitation:** The Gini coefficient measures inequality in the
distribution of recorded stations across states. It does not measure
charging accessibility, infrastructure adequacy, or unmet demand. A low
station count alone does not establish that a market is underserved.

### 2.3 Reported equipment composition is predominantly Level 2

The reported 2026 EVSE equipment-count composition was:

  Equipment type      Share
  ---------------- --------
  Level 1             1.11%
  Level 2            73.01%
  DC Fast            25.88%

The reported DC Fast share was **14.82% in 2020**.

**Business insight:** Level 2 represents the largest share of reported
equipment, while DC Fast represents a substantial portion of the
reported inventory. Equipment composition offers a different perspective
from station counts.

**Planning implication:** Compare both station counts and equipment
composition across regional markets. Consider whether reported equipment
profiles align with regional travel patterns and charging requirements.

**Limitation:** These are reported equipment-count shares, not station
shares or measures of charging activity. Reporting coverage varies; the
comparison should not be treated as definitive evidence of a nationwide
technology transition.

### 2.4 Most recorded stations are Level 2-only

The 2026 station profiles included **68,835 Level 2-only stations
(81.42%)** and **13,421 DC Fast-only stations (15.88%)**.

**Business insight:** The station-level profile reinforces the
prominence of Level 2-only locations. However, station profiles and
equipment-count composition are different measures: one station may
contain multiple pieces of equipment.

**Planning implication:** Use station profiles to understand recorded
location configurations and equipment counts to understand reported
hardware composition. Do not interchange their denominators.

### 2.5 Snapshot record continuity requires cautious interpretation

The 2025--2026 station ID comparison found **67,201 retained records**,
**17,337 newly recorded records**, and **13,483 records absent from the
later snapshot**. Retention was **83.29%**.

**Business insight:** Snapshot records show both additions and absences,
but these differences should not automatically be interpreted as
openings and closures.

**Planning implication:** Treat record continuity as a data-quality and
inventory-change indicator. Validate station status through additional
sources before reporting confirmed openings or closures.

### 2.6 Inventory completeness limits some comparisons

In the 2026 AFDC data, missingness was high for several attributes:

-   Pricing: **88.35%**
-   Facility type: **74.02%**
-   Owner type: **72.77%**

Missing equipment counts should not be interpreted as zero. The primary
state distribution uses the 50 states and DC, excluding territories and
nonstandard or missing state codes.

**Business insight:** The completeness of supporting station attributes
varies materially. Some questions about ownership, facility type, and
pricing cannot be answered reliably from the inventory alone.

**Planning implication:** Include data completeness checks in regional
benchmarking and avoid treating missing values as confirmed absence.

## 3. CHARGED: Site-level operational performance

### 3.1 Energy contribution is concentrated among a relatively small group of sites

The CHARGED hourly volume matrix contains **7,164,856.795 kWh** of
observed energy across **229 DBSCAN-generated virtual sites** and **506
registered chargers**.

  Indicator                                Result
  -------------------------------------- --------
  Top 5 sites' share of network energy     18.32%
  Top 10 sites' share                      27.44%
  Top 20 sites' share                      38.77%
  Site-level energy Gini                   0.5217

Site 33 contributed **623,872.47 kWh**, or **8.71%** of observed network
energy, with three registered chargers.

**Business insight:** Energy contribution is unevenly distributed.
Changes at high-contribution sites may materially affect aggregate
network performance.

**Operational implication:** Establish site-level contribution
monitoring, track changes in each site's share, and investigate
substantial deviations. Evaluate high contribution alongside
availability and capacity; total energy alone is not an efficiency
measure.

**Limitation:** Differences in observed energy may reflect demand, site
characteristics, capacity, data capture, or other factors not available
in this dataset. Energy per registered charger is not utilization.

### 3.2 Five persistent zero-activity sites warrant investigation

Sites **128, 143, 155, 156, and 178** recorded zero energy and zero
duration across all **4,392 hourly timestamps**. Collectively, the five
sites contained **eight registered chargers**.

**Business insight:** These records are clear investigation candidates,
but the data does not establish why no activity was recorded.

**Operational implication:** Verify site operational status, charger
installation and availability, telemetry collection, configuration, and
data completeness. Record investigation outcomes and corrective actions.

**Limitation:** Possible explanations---such as inactive equipment,
telemetry problems, or data collection issues---are hypotheses, not
established causes.

### 3.3 Charger count is associated with energy contribution but does not fully explain it

The correlation between registered charger count and total site energy
was:

-   Pearson correlation: **0.4417**
-   Spearman correlation: **0.7481**

**Business insight:** Sites with more registered chargers generally tend
to have higher energy contribution, particularly in the rank-based
relationship. The difference between Pearson and Spearman indicates that
a simple linear relationship does not fully describe the association.

**Operational implication:** Avoid ranking sites solely by total energy
or charger count. A more complete framework should include charger
uptime, rated capacity, charging-session volume, faults, and
maintenance.

**Limitation:** These are observational associations and do not
establish that adding chargers causes higher energy consumption.

### 3.4 Energy activity varies across hours and months

Average daily network energy was **39,152.22 kWh**. Monthly averages
were:

  Month         Average daily energy (kWh)
  ----------- ----------------------------
  April                          40,532.11
  May                            43,971.94
  June                           39,111.47
  July                           38,059.28
  August                         33,673.52
  September                      39,623.43

May was highest and August lowest. Average daily energy declined
approximately **23.42% from May to August**, then recovered
approximately **17.67% in September**.

Across hourly groups, average energy per site-hour ranged from
approximately **9.6224 kWh at 02:00** to **5.0326 kWh at 18:00**. The
general pattern showed higher recorded energy around midnight--02:00,
lower activity around 17:00--19:00, and a later-evening increase.

**Business insight:** A single aggregate performance figure can conceal
meaningful hourly and monthly variation.

**Operational implication:** Establish comparable hourly and monthly
benchmarks, compare equivalent periods, and investigate deviations from
historical patterns.

**Limitation:** The data covers six months in 2023 and does not
establish recurring annual seasonality. Hourly site aggregates are not
individual sessions, vehicle arrivals, customer demand, or charger
occupancy.

### 3.5 Weekday and weekend differences are modest

Average energy per site-hour was **1,647.85 kWh on weekdays** and
**1,590.85 kWh on weekends**, approximately **3.58% higher on
weekdays**.

**Business insight:** The descriptive difference is relatively modest
compared with hourly and monthly variation.

**Operational implication:** Treat day type as a supplementary
monitoring dimension rather than the primary basis for operational
decisions.

**Limitation:** Statistical significance was not established. These are
averages per site-hour, not total daily customer demand.

### 3.6 Weather adds limited explanatory value in the tested model

The corrected weather-plus-temporal model used **4,392 observations**,
with **R² = 0.8373** and adjusted **R² = 0.8241**. The temporal-only
model had **R² = 0.8353**. Weather partial R² was **0.011778**.

Joint HAC Wald p-values were **0.4760** (lag 24), **0.6344** (lag 48),
and **0.5201** (lag 168). No individual weather predictor or joint
weather block was statistically significant under the tested HAC
specifications.

**Business insight:** Weather variables added limited explanatory value
after temporal patterns were included.

**Operational implication:** Prioritize site-based and time-based
monitoring. Treat weather as supplementary context rather than a primary
predictor.

**Limitation:** Residual autocorrelation remained substantial
(Durbin--Watson 0.286; lag-1 residual ACF 0.8567), and no out-of-sample
forecasting performance was established. HAC inference does not
eliminate autocorrelation or resolve model misspecification.

## 4. CHARGED: Spatial intelligence

### 4.1 Global log-energy spatial association is weak and qualified

Using geodesic, symmetrized, row-standardized KNN weights with k=8 and
9,999 permutations:

  Measure        Moran's I   p-value
  ------------ ----------- ---------
  Raw energy      −0.02051    0.2759
  Log energy      +0.06457    0.0179

The log-energy result is individually significant under the primary
test, but its six-variable FDR-adjusted p-value is **0.0984**. It is
therefore not significant after that broader correction.

Sensitivity tests across k=4, 6, 8, 10, and 12 retained positive
log-energy Moran's I values. Excluding Site 33 and rebuilding KNN
weights produced Moran's I **0.07220**, p-value **0.0112**.

**Business insight:** There is a weak positive spatial association under
the primary log-energy specification, but the evidence is exploratory
and sensitive to the testing framework.

**Planning implication:** Use spatial analysis as supplementary evidence
for further investigation, not as a standalone basis for expansion
decisions.

### 4.2 Four local locations remain significant after local FDR correction

After Benjamini--Hochberg correction across 229 local Moran tests:

  Site ID   Classification     Local Moran's I   Adjusted p-value
  --------- ---------------- ----------------- ------------------
  170       High--Low                −0.127590           0.022900
  157       High--Low                −0.814568           0.022900
  195       High--Low                −0.554307           0.028625
  208       Low--Low                 +0.369416           0.028625

No High--High clusters remained significant after local FDR correction.

**Business insight:** Three High--Low outliers and one Low--Low location
are candidates for targeted investigation under the selected spatial
weights.

**Planning implication:** Compare these locations with operational,
infrastructure, and geographic context before assigning business
meaning.

**Limitation:** Local classifications do not establish that a site is
underserved, overperforming, or commercially attractive.

### 4.3 Geographic proximity alone does not explain site performance

Nearest-neighbor distance had a median of **0.635277 km**, mean of
**0.956231 km**, and maximum of **7.061318 km**. Nearest-neighbor
distance had virtually no correlation with energy or charger count.

**Business insight:** Simple proximity does not explain differences in
recorded site energy or charger count.

**Planning implication:** Combine geographic analysis with demand,
capacity, road networks, and realistic travel-time accessibility.

**Limitation:** KNN neighborhoods are analytical relationships, not
service areas or road-travel catchments. The analysis does not identify
underserved communities, coverage gaps, or optimal locations.

## 5. Consolidated business insight register

  ------------------------------------------------------------------------
  ID                Insight            Primary audience  Implication
  ----------------- ------------------ ----------------- -----------------
  AFDC-01           National inventory Planners          Monitor growth
                    expanded                             alongside demand
                    substantially, but                   and capacity.
                    recorded growth                      
                    slowed in 2026.                      

  AFDC-02           Recorded           Planners          Conduct regional
                    infrastructure is                    benchmarking and
                    geographically                       further coverage
                    concentrated.                        analysis.

  AFDC-03           Level 2 represents Planners          Compare regional
                    most reported EVSE                   equipment
                    equipment.                           composition.

  AFDC-04           Most recorded      Planners          Distinguish
                    stations are Level                   station profiles
                    2-only.                              from equipment
                                                         counts.

  OPS-01            Energy             Operators         Monitor leading
                    contribution is                      sites and
                    concentrated among                   contribution
                    a relatively small                   changes.
                    group of sites.                      

  OPS-02            Five sites         Operators         Investigate site
                    recorded zero                        status and
                    energy and                           telemetry
                    duration                             integrity.
                    throughout the                       
                    observation                          
                    period.                              

  OPS-03            Charger count is   Operators         Use multiple
                    associated with                      operational
                    energy                               indicators.
                    contribution but                     
                    does not fully                       
                    explain it.                          

  OPS-04            Energy activity    Operators         Establish
                    varies by hour and                   comparable
                    month.                               temporal
                                                         benchmarks.

  OPS-05            Weekday--weekend   Operators         Use day type as a
                    differences are                      supplementary
                    modest and                           dimension.
                    descriptive.                         

  OPS-06            Weather adds       Operators         Prioritize
                    limited                              temporal
                    explanatory value                    monitoring.
                    in the tested                        
                    model.                               

  SP-01             Log-energy shows   Planners          Use spatial
                    weak positive                        analysis as
                    spatial                              supporting
                    association under                    evidence.
                    the primary                          
                    individual test.                     

  SP-02             Four local         Planners          Investigate with
                    locations remain                     additional
                    significant after                    context.
                    local FDR                            
                    correction.                          

  SP-03             No tested variable Planners          Avoid definitive
                    remains                              spatial claims.
                    significant after                    
                    the six-variable                     
                    correction.                          

  SP-04             Nearest-neighbor   Planners          Add demand and
                    distance has                         accessibility
                    virtually no                         data.
                    correlation with                     
                    energy or charger                    
                    count.                               
  ------------------------------------------------------------------------

## 6. Overall business interpretation

The evidence points to two complementary priorities.

For **network operators**, improve site-level visibility. Energy
contribution is concentrated, and five persistent zero-activity records
require investigation. Monitoring high-contribution sites, checking
exceptions, and introducing multi-indicator performance measures would
strengthen operational oversight.

For **infrastructure planners**, move beyond national station counts.
The AFDC inventory is geographically concentrated, but the available
evidence cannot determine whether lower-inventory markets are
underserved. Infrastructure inventory should be combined with EV
adoption, population, transportation, and accessibility data before
making expansion decisions.

The overall shift is from counting infrastructure toward understanding
its distribution, recorded performance, and the additional evidence
needed for decisions.
