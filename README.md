# EV Charging Infrastructure & Operational Intelligence

**An end-to-end Data Science, analytics, and business intelligence project applying statistical analysis to U.S. EV charging infrastructure and Los Angeles charging-network operations to identify infrastructure patterns, operational performance signals, and planning priorities.**

[![Python](https://img.shields.io/badge/Python-3.12-3776AB?logo=python&logoColor=white)](https://www.python.org/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-SQL-4169E1?logo=postgresql&logoColor=white)](https://www.postgresql.org/)
[![Power BI](https://img.shields.io/badge/Power%20BI-DAX-F2C811?logo=powerbi&logoColor=black)](https://powerbi.microsoft.com/)

**[Project Documentation](docs/project_summary.md) · [Business Insights](docs/business_insights.md) · [Recommendations](docs/recommendations.md) · [Executive Summary](docs/executive_summary.md)**

---

## Project Overview

How can infrastructure planners and charging-network operators move beyond counting charging stations to better understand where infrastructure is concentrated and how charging networks perform?

This project analyzes two complementary but independent datasets:

- **AFDC:** historical U.S. electric vehicle charging-station inventory snapshots from 2020 to 2026.
- **CHARGED:** site-level charging operations in Los Angeles from April to September 2023.

The work spans data assessment, exploratory analysis, data-quality evaluation, PostgreSQL database engineering, SQL analytics, statistical analysis, Power BI data modelling, dashboard development, and business recommendations.

The datasets are analyzed separately because they differ in geography, observation period, population, and analytical grain. They are not treated as a single combined statistical population.

## Project at a Glance

| Dimension | Result |
|---|---:|
| AFDC station-snapshot records | 402,126 |
| AFDC snapshot period | 2020–2026 |
| AFDC stations in 2026 snapshot | **84,538** |
| AFDC inventory increase, 2020–2026 | **208.43%** |
| California share of 2026 national inventory | **24.08%** |
| CHARGED virtual sites | 229 |
| Registered CHARGED chargers | 506 |
| CHARGED hourly site-operation observations | 1,005,768 |
| CHARGED observed energy | **7,164,856.795 kWh** |
| CHARGED observed duration | 1,031,101.565 hours |
| CHARGED observation period | April–September 2023 |
| Analytical PostgreSQL views | 7 |
| Power BI report pages | 4 |

## Key Findings

### 1. U.S. charging infrastructure expanded, while inventory remained geographically concentrated

- Recorded AFDC station inventory increased from 27,409 in 2020 to 84,538 in 2026, a **208.43% increase**.
- The 2026 inventory recorded year-over-year growth of **4.78%**.
- California accounted for 20,356 stations, approximately **24.08% of the full 2026 national inventory**.
- The five largest states accounted for 45.96% of the 2026 inventory.

These figures describe recorded AFDC inventory snapshots. They do not independently verify physical construction, station closures, infrastructure adequacy, or equitable access.

### 2. Charging energy was concentrated across a subset of Los Angeles virtual sites

- The top 10 sites accounted for **27.44%** of observed network energy.
- The top 20 sites accounted for **38.77%**.
- Site 33 contributed 623,872.47 kWh, or 8.71% of observed network energy.
- Five virtual sites recorded zero energy and zero duration across all 4,392 observed timestamps.

The five zero-activity sites are investigation priorities, not confirmed equipment failures or permanently inactive physical stations.

### 3. Charging activity varied by hour and month

- Average energy per site-hour observation ranged from approximately 9.62 kWh at 02:00 to 5.03 kWh at 18:00.
- Average daily network energy was highest in May 2023 (43,971.94 kWh) and lowest in August 2023 (33,673.52 kWh).
- September showed a recovery to 39,623.43 kWh per day.

The observations cover six months and should not be generalized into a full-year seasonal pattern.

### 4. Statistical and spatial analysis identified signals—but also important uncertainty

- A multivariable weather-plus-temporal regression model was evaluated against a temporal-only model. Weather predictors added limited explanatory value (partial R² = 0.011778), and the joint weather block was not statistically significant under the tested HAC specifications.
- Residual diagnostics identified substantial autocorrelation, which limits the strength of conventional model interpretation.
- Log-transformed site energy showed a positive global spatial association in the primary KNN analysis (Moran's I = 0.06457, p = 0.0179). However, this result was not significant after the separate six-variable multiple-testing correction (adjusted p = 0.0984).
- Local Moran's I analysis with Benjamini–Hochberg correction identified four locally significant sites; no High–High clusters were identified.

These analyses demonstrate statistical modelling, diagnostics, spatial inference, robustness checks, and multiple-testing control. They are supporting analytical evidence—not proof of weather causality, physical-site clustering, accessibility, or underserved areas.

## Business Recommendations

The analysis was translated into six recommendations for EV charging network operators and infrastructure planners:

| ID | Recommendation | Priority |
|---|---|---|
| OPS-01 | Establish site-level energy contribution monitoring | Very high |
| OPS-02 | Investigate persistent zero-activity sites | Very high |
| OPS-03 | Establish comparable hourly and monthly performance benchmarks | High |
| OPS-04 | Evaluate sites using multiple operational indicators | High |
| PLAN-01 | Develop regional infrastructure benchmarks | High |
| PLAN-02 | Integrate infrastructure inventory with demand and accessibility data | High |

Priorities are qualitative, based on the analytical evidence and operational relevance; they are not quantified impact or return-on-investment scores.

See the [full recommendations](docs/recommendations.md) for implementation sequencing, additional data requirements, and suggested monitoring measures.

## Power BI Dashboard

The project includes a four-page Power BI report built on the validated analytical model. The screenshots below provide a preview of the report; the interactive PBIX file is available for download and exploration in Power BI Desktop.

### 1. AFDC — National Trends

Annual inventory growth and EVSE composition.

![AFDC National Trends dashboard](docs/images/01-afdc-national-trends.png)

### 2. AFDC — State Distribution

State-level inventory distribution and rankings.

![AFDC State Distribution dashboard](docs/images/02-afdc-state-distribution.png)

### 3. CHARGED — Network Performance

Site-level energy, duration, activity status, and comparisons.

![CHARGED Network Performance dashboard](docs/images/03-charged-network-performance.png)

### 4. CHARGED — Temporal & Weather Analysis

Hourly, weekday, monthly, and weather-associated patterns.

![CHARGED Temporal and Weather Analysis dashboard](docs/images/04-charged-temporal-weather.png)

**[Power BI dashboard file](powerbi/AFDC_CHARGED_Dashboard.pbix)** · **[Dashboard design specification](docs/power_bi/dashboard_design_specification.md)**

The PBIX file can be opened with Power BI Desktop. An online public report link is not currently available; the report has not been published to Power BI Service.

## Dashboard Walkthrough

Watch the video walkthrough to explore the four interactive Power BI dashboard pages, key findings, and analytical insights.

[**Watch the Dashboard Walkthrough**](https://drive.google.com/file/d/1MXjSct4cUWj0bKzEju6mjhWvY4DpAYwD/view?usp=sharing)

## Project Presentation

Explore the project presentation for a concise walkthrough of the analytical approach, key findings, statistical results, and business recommendations.

**[View the project presentation on Google Slides](https://docs.google.com/presentation/d/17AvQpCm3ovIzor6lWENq4whmqmo4Kfaw/edit?usp=sharing)**

## Data Science & Technical Highlights

This project demonstrates applied Data Science practices across the analytical lifecycle—not only dashboard development.

| Data Science / Technical Area | Practices & Methods |
|---|---|
| **Data acquisition and quality engineering** | Source assessment, schema inspection, missing-data profiling, duplicate and identifier checks, validation rules, data-quality flags |
| **Exploratory data analysis** | Distribution analysis, concentration analysis, descriptive statistics, group comparisons, temporal pattern exploration |
| **Data transformation and analytical feature construction** | Data cleaning, standardized fields, local-time feature derivation, hourly/weekday/monthly dimensions, site-level aggregation |
| **Statistical analysis and inference** | Correlation analysis, multivariable regression, partial R², heteroskedasticity/autocorrelation-consistent (HAC) inference |
| **Spatial Data Science** | Geodesic distance analysis, K-nearest-neighbor spatial weights, Global Moran's I, Local Moran's I, permutation tests |
| **Statistical diagnostics and robustness** | Residual autocorrelation diagnostics, sensitivity analysis across KNN specifications, influential-site exclusion checks |
| **Multiple hypothesis testing** | Benjamini–Hochberg false-discovery-rate correction for local spatial tests and cross-variable comparisons |
| **Data engineering and SQL** | PostgreSQL schemas, relational keys, indexes, reusable analytical views, aggregation and joins at controlled data grains |
| **Business intelligence and communication** | Power BI semantic modelling, DAX measures, interactive dashboards, evidence-based recommendations |
| **Programming and version control** | Python, Pandas, NumPy, SQL, Git, GitHub |

**Data Science scope:** The project emphasizes data preparation, exploratory analysis, statistical inference, spatial analysis, model diagnostics, and communicating uncertainty. It does not currently include a predictive machine-learning model or a production forecasting system.

## Data Science Workflow

The project follows an applied analytical workflow:

1. **Problem framing and source assessment** — define infrastructure and operational questions; assess data coverage, grain, and suitability.
2. **Data preparation and quality assessment** — inspect schemas, missingness, duplicates, identifiers, timestamps, and geographic fields; document data limitations.
3. **Exploratory data analysis** — characterize distributions, infrastructure concentration, site performance, and temporal patterns.
4. **Data engineering and aggregation** — build PostgreSQL source schemas and seven reusable analytical views while preserving each dataset's grain.
5. **Feature construction** — derive local-time dimensions (hour, weekday, date, month), site-level performance measures, and spatial-neighborhood structures.
6. **Statistical modelling and inference** — compare temporal and weather-plus-temporal regression specifications; evaluate partial explanatory contribution and HAC-based joint tests.
7. **Spatial statistical analysis** — construct geodesic KNN weights; calculate global and local Moran statistics; use permutation inference and multiple-testing correction.
8. **Diagnostics and robustness analysis** — examine residual autocorrelation, test alternative neighborhood sizes, and assess sensitivity to excluding a high-energy site.
9. **Business intelligence and communication** — develop a Power BI semantic model, DAX measures, and four interactive report pages.
10. **Decision support** — translate evidence into six operational and infrastructure-planning recommendations.
11. **Documentation and reproducibility** — document methods, assumptions, limitations, and outstanding QA work.

The statistical work is inferential and exploratory. Predictive machine learning, out-of-sample forecasting, and causal evaluation are outside the current project scope.

## Data Sources & Attribution

### 1. Alternative Fuels Data Center (AFDC)

- **Provider:** U.S. Department of Energy (DOE), through the National Laboratory of the Rockies (NLR), operated by the Alliance for Energy Innovation, LLC.
- **Source:** [AFDC — Alternative Fueling Station Data Downloads](https://afdc.energy.gov/data_download)
- **Coverage used:** Historical U.S. charging-station inventory snapshots from 2020 to 2026.
- **Records:** 402,126 station-snapshot records.
- **Grain:** One station per snapshot year.

The AFDC data is provided by DOE/NLR/Alliance under its published data-download terms. The source data is provided “as is.” This project is an independent analysis and is not affiliated with or endorsed by DOE, NLR, or the Alliance.

### 2. CHARGED

- **Dataset:** [CHARGED — City-scale and Harmonized Dataset for Global EV Charging Demand Analysis](https://github.com/IntelligentSystemsLab/CHARGED)
- **Research paper:** Guo, Z., You, L., Zhu, R., Zhang, Y., & Yuen, C. (2025). *A City-scale and Harmonized Dataset for Global Electric Vehicle Charging Demand Analysis*. Scientific Data, 12, Article 1254.
- **Paper DOI:** [https://doi.org/10.1038/s41597-025-05584-7](https://doi.org/10.1038/s41597-025-05584-7)
- **Coverage used:** Los Angeles, April 1–September 30, 2023.
- **Records used:** 229 DBSCAN-generated virtual sites, 506 registered chargers, 1,005,768 hourly site-operation observations, and 4,392 hourly weather observations.

The CHARGED dataset paper should be cited when using or describing this dataset. The analysis in this repository is an independent application of the released data; citing the dataset paper does not imply that the dataset authors conducted, reviewed, or endorsed the analyses or conclusions in this project.

The CHARGED sites are algorithmically generated spatial clusters and should not automatically be interpreted as independently verified physical stations.

### Recommended citation

```text
Guo, Z., You, L., Zhu, R., Zhang, Y., & Yuen, C. (2025).
A City-scale and Harmonized Dataset for Global Electric Vehicle
Charging Demand Analysis. Scientific Data, 12, Article 1254.
https://doi.org/10.1038/s41597-025-05584-7
```

### BibTeX

```bibtex
@article{guo2025a,
  author  = {Guo, Zihan and You, Linlin and Zhu, Rui and
             Zhang, Yan and Yuen, Chau},
  title   = {A City-scale and Harmonized Dataset for Global
             Electric Vehicle Charging Demand Analysis},
  journal = {Scientific Data},
  volume  = {12},
  pages   = {1254},
  year    = {2025},
  doi     = {10.1038/s41597-025-05584-7}
}
```

## Repository Structure

```text
ev-charging-infrastructure-operational-intelligence/
├── docs/
│   ├── images/
│   │   ├── 01-afdc-national-trends.png
│   │   ├── 02-afdc-state-distribution.png
│   │   ├── 03-charged-network-performance.png
│   │   └── 04-charged-temporal-weather.png
│   ├── business_insights.md
│   ├── executive_summary.md
│   ├── recommendations.md
│   ├── project_progress.md
│   ├── project_summary.md
│   ├── power_bi/
│   ├── sql/
│   └── statistical_analysis/
├── powerbi/
│   ├── AFDC_CHARGED_Analytics.pbix
│   └── AFDC_CHARGED_Dashboard.pbix
├── presentation/
│   └── EV_Charging_Network_Intelligence.pptx
└── ...
```

## Limitations & Interpretation Safeguards

- AFDC and CHARGED represent different datasets, geographies, time periods, and analytical populations; they are not combined as one statistical population.
- AFDC snapshot changes do not independently confirm station openings or closures. Reporting coverage and classification can change over time.
- Missing equipment counts are not interpreted as zero.
- CHARGED hourly observations are site-hour aggregates, not individual charging sessions.
- The 229 CHARGED sites are DBSCAN-generated virtual sites, not necessarily independently verified physical stations.
- Energy per registered charger is not a direct utilization measure; duration is not charger occupancy.
- Weather relationships are observational and do not establish causality. Residual autocorrelation remains an important modelling limitation.
- Spatial proximity and statistical association do not establish road accessibility, service adequacy, or underserved status.
- The six-month CHARGED observation window does not establish annual seasonality.
- The project does not estimate profitability, return on investment, or causal operational impact because the required financial and intervention data are not available.
- The weather regression is not a validated forecasting model; no out-of-sample predictive performance has been established.
- Statistical significance is interpreted alongside effect size, model diagnostics, sensitivity analysis, and multiple-testing adjustments.

## Documentation

- [Project summary](docs/project_summary.md)
- [Business insights](docs/business_insights.md)
- [Executive summary](docs/executive_summary.md)
- [Recommendations and implementation roadmap](docs/recommendations.md)
- [Power BI dashboard design specification](docs/power_bi/dashboard_design_specification.md)

## Author

**Hizkia Febrian Gultom**

Data Science Portfolio Project

---

This is an independent analytical project using publicly available research and government datasets. Findings and recommendations are based on the available data, defined analytical methods, and documented limitations. The project is not affiliated with or endorsed by the U.S. Department of Energy or the organizations responsible for the source datasets.
