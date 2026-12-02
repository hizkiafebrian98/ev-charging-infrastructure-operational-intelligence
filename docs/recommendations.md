# EV Charging Network Intelligence

## Business Recommendations and Prioritization

**Audience:** EV charging network operators and infrastructure planners\
**Basis:** Validated AFDC and CHARGED analysis\
**Prioritization method:** Qualitative assessment of operational
relevance and strength of available evidence; not a measured impact
score or financial-return ranking.

## 1. Recommendation overview

  -----------------------------------------------------------------------
  ID                Recommendation    Priority          Primary audience
  ----------------- ----------------- ----------------- -----------------
  OPS-01            Establish         Very high         Network operators
                    site-level energy                   
                    contribution                        
                    monitoring                          

  OPS-02            Investigate       Very high         Network operators
                    persistent                          
                    zero-activity                       
                    sites                               

  OPS-03            Establish         High              Network operators
                    comparable                          
                    temporal                            
                    performance                         
                    benchmarks                          

  OPS-04            Evaluate site     High              Network operators
                    performance using                   
                    multiple                            
                    operational                         
                    indicators                          

  PLAN-01           Develop regional  High              Infrastructure
                    infrastructure                      planners
                    benchmarking                        

  PLAN-02           Integrate         High              Infrastructure
                    infrastructure                      planners
                    inventory with                      
                    demand and                          
                    accessibility                       
                    data                                
  -----------------------------------------------------------------------

## 2. Operational recommendations

### OPS-01 --- Establish site-level energy contribution monitoring

**Priority:** Very high

**Evidence** - Top 10 sites contribute 27.44% of observed network
energy. - Top 20 sites contribute 38.77%. - Site 33 contributes
623,872.47 kWh, or 8.71%, with three registered chargers.

**Recommended action**

Implement a recurring site-level monitoring process that tracks energy
contribution and changes over time.

**Proposed activities** 1. Rank sites by observed energy contribution.
2. Track each site's share of total network energy over comparable
periods. 3. Flag material increases or decreases for investigation. 4.
Review high-contribution sites alongside availability, capacity, and
maintenance indicators.

**Expected business value**

Focuses operational attention on sites that have a disproportionate
influence on aggregate recorded energy performance.

**Additional data required**

Charger uptime and availability, rated capacity, charging sessions,
faults, and maintenance history.

**Success measures to consider**

-   Coverage of sites included in routine monitoring.
-   Percentage of high-contribution sites with current availability and
    capacity data.
-   Number of material contribution changes investigated and resolved.

These are proposed management measures; baseline targets have not been
established by the analysis.

### OPS-02 --- Investigate persistent zero-activity sites

**Priority:** Very high

**Evidence**

Sites 128, 143, 155, 156, and 178 recorded zero energy and zero duration
across all 4,392 hourly timestamps. Collectively, these sites contained
eight registered chargers.

**Recommended action**

Conduct a targeted investigation to determine whether the observations
reflect genuine inactivity, equipment issues, telemetry problems, or
data-quality limitations.

**Proposed activities** 1. Verify site operational status during the
observation period. 2. Confirm whether registered chargers were
installed and available. 3. Review telemetry collection and data
completeness. 4. Check configuration and fault records. 5. Document
investigation findings and corrective actions.

**Expected business value**

Distinguishes operational exceptions from reporting anomalies and
reduces the risk of persistent records being overlooked.

**Additional data required**

Site status, charger status, telemetry logs, fault records, installation
information, and maintenance history.

**Success measures to consider**

-   All five sites receive a documented status review.
-   Each zero-activity record is classified with a verified explanation
    or explicitly unresolved status.
-   Corrective actions are assigned where required.

The current analysis does not establish the cause of zero activity.

### OPS-03 --- Establish comparable temporal performance benchmarks

**Priority:** High

**Evidence** - Average energy per site-hour ranged from approximately
9.6224 kWh at 02:00 to 5.0326 kWh at 18:00. - Average daily energy
declined approximately 23.42% from May to August 2023. - September
recovered approximately 17.67% from August.

**Recommended action**

Create hourly and monthly performance benchmarks for the network and
individual sites.

**Proposed activities** 1. Track energy by site and hour. 2. Compare
equivalent time periods rather than unlike periods. 3. Maintain
historical baselines as additional observations become available. 4.
Investigate deviations before classifying them as operational problems.
5. Separate site-level changes from network-wide changes.

**Expected business value**

Provides a consistent basis for operational reviews and helps reveal
changes that may be hidden by aggregate totals.

**Additional data required**

Longer historical records, session-level data, charger availability, and
demand indicators.

**Limitation**

The current six-month dataset does not establish recurring annual
seasonality. Hourly site aggregates do not directly measure arrivals,
sessions, or occupancy.

### OPS-04 --- Evaluate site performance using multiple operational indicators

**Priority:** High

**Evidence**

The correlation between charger count and total site energy was 0.4417
(Pearson) and 0.7481 (Spearman).

**Recommended action**

Develop a multi-indicator site performance framework rather than
evaluating sites solely by total energy or registered charger count.

**Proposed indicators** - Total energy delivered. - Registered and
operational charger counts. - Charger uptime and availability. -
Charging-session volume. - Rated charging capacity. - Fault frequency
and maintenance history.

**Expected business value**

Provides a more complete basis for comparing sites and identifying where
additional operational investigation is needed.

**Additional data required**

Session-level records, charger specifications, uptime, fault logs, and
maintenance data.

**Limitation**

The observed correlations are not causal evidence. Energy per registered
charger is not utilization.

## 3. Infrastructure planning recommendations

### PLAN-01 --- Develop regional infrastructure benchmarking

**Priority:** High

**Evidence** - California accounts for 20,356 stations, approximately
24.08% of the full 2026 national inventory. - The five largest states
account for 45.96%. - The 2026 state-level Gini coefficient is 0.5927. -
Reported 2026 EVSE composition is 1.11% Level 1, 73.01% Level 2, and
25.88% DC Fast.

**Recommended action**

Develop state-level infrastructure profiles that compare inventory
scale, growth, and reported equipment composition.

**Proposed activities** 1. Compare station counts across states. 2.
Compare Level 1, Level 2, and DC Fast equipment composition. 3. Track
inventory changes across snapshots. 4. Document missingness and
reporting coverage. 5. Identify regions that warrant further demand and
accessibility analysis.

**Expected business value**

Provides a structured regional comparison and helps planners identify
where additional investigation may be useful.

**Additional data required**

EV registrations, population, traffic patterns, road networks, and
accessibility indicators.

**Limitation**

A low station count or a high concentration statistic does not
independently establish underserved status or infrastructure inadequacy.
AFDC snapshot changes do not independently verify station openings and
closures.

### PLAN-02 --- Integrate infrastructure inventory with demand and accessibility data

**Priority:** High

**Evidence** - AFDC inventory is geographically concentrated across
states. - CHARGED spatial analysis provides exploratory local patterns
but does not establish accessibility or underserved areas. -
Nearest-neighbor distance showed virtually no correlation with site
energy or charger count.

**Recommended action**

Develop a geographic planning framework that combines verified
infrastructure locations with demand and accessibility indicators.

**Proposed activities** 1. Integrate verified physical station locations
with EV registration data. 2. Add population distribution and
road-network data. 3. Calculate realistic travel-time and geographic
coverage indicators. 4. Compare infrastructure availability with
regional EV adoption and demand. 5. Identify potential coverage gaps for
further validation.

**Expected business value**

Creates a stronger evidence base for evaluating potential infrastructure
gaps and future expansion areas.

**Additional data required**

Verified physical station coordinates, EV registrations, population
distribution, road networks, travel times, and charging capacity.

**Limitation**

The current project does not establish optimal station locations,
underserved communities, or unmet demand.

## 4. Proposed implementation sequence

This is a practical sequence for consideration. It is not a delivery
schedule derived from the dataset.

  -------------------------------------------------------------------------
  Sequence          Focus             Recommendations   Proposed outcome
  ----------------- ----------------- ----------------- -------------------
  1\. Immediate     Verify exceptions OPS-01, OPS-02    Better visibility
  operational       and monitor                         into
  investigation     influential sites                   high-contribution
                                                        sites and
                                                        persistent
                                                        zero-activity
                                                        records

  2\. Operational   Establish         OPS-03, OPS-04    More complete site
  monitoring        comparable                          and network
  framework         benchmarks and                      performance reviews
                    richer                              
                    performance                         
                    measures                            

  3\. Regional      Compare state     PLAN-01           Consistent regional
  infrastructure    inventory and                       infrastructure
  assessment        equipment                           profiles
                    composition                         

  4\. Demand and    Integrate demand  PLAN-02           Better-supported
  accessibility     and geographic                      assessment of
  analysis          context                             potential coverage
                                                        gaps
  -------------------------------------------------------------------------

## 5. Data acquisition roadmap

  -----------------------------------------------------------------------
  Data category           Required fields or      Recommendations enabled
                          information             
  ----------------------- ----------------------- -----------------------
  Charger operations      Uptime, availability,   OPS-01, OPS-04
                          rated capacity          

  Charging sessions       Session counts,         OPS-03, OPS-04
                          start/end times, energy 
                          delivered               

  Maintenance             Faults, outages, repair OPS-02, OPS-04
                          history                 

  Commercial              Revenue, tariffs,       Future financial
                          electricity costs       analysis

  EV adoption             EV registrations by     PLAN-01, PLAN-02
                          geography               

  Demographics            Population and          PLAN-02
                          distribution            

  Transportation          Road networks and       PLAN-02
                          travel times            

  Infrastructure          Verified physical       PLAN-01, PLAN-02
                          station locations and   
                          capacity                
  -----------------------------------------------------------------------

## 6. Decision boundaries and future analytical opportunities

The current evidence supports operational monitoring, investigation
priorities, and further regional planning analysis. It does not
establish:

-   Charger utilization or occupancy.
-   Individual customer arrivals or session demand.
-   Causes of persistent zero activity.
-   Site profitability or investment returns.
-   Optimal charger allocation or station locations.
-   Underserved communities or confirmed geographic coverage gaps.
-   A validated weather-based forecasting model.

Future work could investigate financial performance, demand forecasting,
capacity planning, or location optimization, but these would require
additional operational, commercial, demand, and geographic data.

## 7. Executive recommendation

Network operators should first improve site-level operational visibility
by monitoring high-contribution sites and investigating the five
persistent zero-activity records. They should then strengthen
performance reviews with comparable temporal benchmarks and multiple
operational indicators.

Infrastructure planners should develop regional inventory benchmarks and
move toward demand- and accessibility-based analysis. AFDC station
counts and CHARGED spatial patterns are useful starting points, but
neither independently identifies underserved markets or optimal
expansion locations.

The recommended direction is to move from infrastructure counts toward
evidence-based network operations and regional infrastructure planning.
