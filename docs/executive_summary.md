# EV Charging Network Intelligence

## Executive Summary

### Infrastructure Growth, Geographic Distribution, and Operational Performance

**Intended audience:** EV charging network operators and infrastructure
planners\
**Evidence base:** Alternative Fuels Data Center (AFDC), 2020--2026;
CHARGED Los Angeles operational observations, April--September 2023.

## Executive overview

The expansion of electric vehicle charging infrastructure creates a need
to understand not only where charging stations are located, but also how
infrastructure is distributed and how charging networks perform
operationally.

This project examines these dimensions through two complementary
datasets. The AFDC inventory provides a national perspective on recorded
charging infrastructure across the United States from 2020 to 2026. The
CHARGED dataset provides an operational perspective through hourly
observations from 229 DBSCAN-generated virtual sites in Los Angeles
between April and September 2023.

The findings point to three important considerations: continued
infrastructure expansion, geographic concentration, and uneven
operational energy contributions across sites.

**Central message:** EV charging infrastructure planning should move
beyond counting stations toward understanding infrastructure
distribution, site-level operational performance, and regional demand.

## 1. Infrastructure has expanded, but national counts do not tell the whole story

The AFDC inventory increased from **27,409 stations in 2020 to 84,538 in
2026**, an increase of approximately **208.43%**. However, recorded
annual growth slowed to **4.78%** in the 2026 snapshot.

Infrastructure is geographically concentrated. California accounts for
approximately **24.08%** of the full 2026 national inventory, while the
five largest states account for **45.96%**.

Reported 2026 EVSE composition was **73.01% Level 2**, **25.88% DC
Fast**, and **1.11% Level 1**.

**Planning implication:** National station counts should be complemented
by regional benchmarking, EV adoption data, and geographic accessibility
analysis. Equipment composition should be considered separately from
station counts.

## 2. Operational energy contributions are concentrated across sites

The CHARGED hourly energy matrix records approximately **7.16 million
kWh** across **229 virtual sites** and **506 registered chargers**.

The top 10 sites account for **27.44%** of total observed energy, while
the top 20 account for **38.77%**. Site 33 alone contributes **8.71%**.

The analysis also identifies five sites---128, 143, 155, 156, and
178---with zero recorded energy and duration across all 4,392 hourly
timestamps. These sites collectively contain eight registered chargers.

**Operational implication:** Network operators should monitor
high-contribution sites and investigate persistent zero-activity
records. Investigation should verify site status, charger availability,
telemetry, and data completeness rather than assume equipment failure.

## 3. Temporal patterns support operational monitoring

Average daily network energy was highest in May at approximately
**43,972 kWh** and lowest in August at approximately **33,674 kWh**.
Recorded energy also varied by hour, with higher average energy per
site-hour in the early morning and lower levels in the late afternoon.

The weekday average was approximately **3.58% higher** than the weekend
average.

The tested weather-plus-temporal model found that weather variables
added limited explanatory value after temporal patterns were included.
However, substantial residual autocorrelation and the absence of
out-of-sample validation limit the model's forecasting use.

**Operational implication:** Establish comparable hourly and monthly
benchmarks and investigate deviations from historical patterns. The
available aggregate observations should not be interpreted as direct
measures of customer arrivals, charging sessions, or charger occupancy.

## 4. Spatial analysis is supporting evidence, not a definitive expansion answer

The primary log-energy spatial analysis produced Moran's I of
**0.06457** with an individual p-value of **0.0179**. However, the
result did not remain statistically significant after the broader
six-variable multiple-testing correction (adjusted p-value **0.0984**).

Four local locations remained significant after local FDR correction.
These are exploratory investigation signals, not proof of underserved
communities or overperforming locations.

**Planning implication:** Spatial analysis should be combined with
verified station locations, EV registrations, population distribution,
road networks, and travel-time accessibility before drawing conclusions
about infrastructure gaps.

## 5. Recommended actions

The project supports six recommendations:

1.  **Monitor site-level energy contribution.** Track high-contribution
    sites and changes in their share of network energy.
2.  **Investigate persistent zero-activity sites.** Verify operational
    status, charger availability, and telemetry integrity.
3.  **Establish temporal performance benchmarks.** Compare equivalent
    hourly and monthly periods.
4.  **Evaluate sites using multiple operational indicators.**
    Incorporate uptime, rated capacity, session volume, and maintenance
    information.
5.  **Develop regional infrastructure benchmarking.** Compare station
    counts and reported equipment composition across states.
6.  **Integrate infrastructure inventory with demand and accessibility
    data.** Build a stronger evidence base for regional planning.

The first two recommendations are the highest immediate operational
priorities. The planning recommendations require additional demand and
geographic datasets.

## Conclusion

For network operators, the immediate opportunity is to improve
operational visibility, monitor high-contribution sites, and investigate
persistent zero-activity records. For infrastructure planners, the
priority is to connect inventory with regional EV adoption, demand, and
accessibility indicators.

The next stage of infrastructure intelligence should integrate
operational, geographic, and demand-side information to support more
defensible decisions about network performance and future infrastructure
development.

## Scope and limitations

AFDC and CHARGED represent different populations, geographies,
observation periods, and analytical purposes. They are complementary
evidence sources and should not be treated as one integrated statistical
population.

CHARGED virtual sites are DBSCAN-generated clusters and are not
necessarily independently verified physical stations. Hourly site
observations are aggregate records rather than individual charging
sessions. Energy per registered charger is not utilization, and
accumulated duration is not charger occupancy.

The project does not establish site profitability, customer demand,
optimal infrastructure locations, or underserved communities. Weather
findings are observational and do not demonstrate causality. Additional
operational, commercial, demographic, and transportation data would be
required to address these questions.

## Data sources

-   Alternative Fuels Data Center (AFDC) infrastructure inventory
    snapshots, 2020--2026.
-   CHARGED hourly operational dataset, Los Angeles, April--September
    2023.
-   Project analytical views, SQL analysis, statistical analysis, and
    Power BI model.
