# EV Charging Infrastructure & Operational Intelligence

## Project Overview

An end-to-end data analytics and business intelligence project investigating electric vehicle (EV) charging infrastructure deployment and charging operations.

The project combines US charging infrastructure data with hourly charging activity data to identify geographic patterns, infrastructure composition, operational trends, and potential business opportunities.

## Business Objectives

1. Analyze the geographic distribution of public EV charging infrastructure across the United States.
2. Examine historical changes in charging station and port inventory.
3. Investigate charging energy and duration patterns across Los Angeles charging sites.
4. Explore relationships between charging activity, electricity pricing, and weather conditions.
5. Develop interactive dashboards to communicate actionable business insights.

## Analytical Domains

### 1. US Charging Infrastructure

**Dataset:** Alternative Fuels Data Center (AFDC)

Focus:
- Geographic infrastructure distribution
- Charging station and port composition
- Charging network and ownership analysis
- Historical inventory comparisons
- State-level infrastructure differences

### 2. Charging Operations

**Dataset:** CHARGED — Los Angeles subset

Focus:
- Hourly charging energy
- Charging duration
- Temporal demand patterns
- Site-level operational comparisons
- Electricity pricing and weather relationships

These domains will be analyzed separately because their datasets do not establish a reliable station-level relationship.

## Technology Stack

| Category | Technologies |
|---|---|
| Programming | Python |
| Data Analysis | Pandas, NumPy |
| Visualization | Matplotlib, Seaborn, Power BI |
| Database | PostgreSQL |
| Query Language | SQL |
| Business Intelligence | Power BI, DAX |
| Version Control | Git, GitHub |

## Project Workflow

1. Project initialization and environment setup
2. Data acquisition and source assessment
3. Exploratory data analysis
4. Data quality, cleaning, and ETL
5. Database engineering and SQL analytics
6. Statistical and business analysis
7. Power BI data modelling and DAX
8. Dashboard development
9. Business insights and recommendations
10. Quality assurance and reproducibility
11. Documentation and portfolio publication

## Repository Structure

```text
data/          Raw and processed datasets
notebooks/     Exploratory analysis and analytical notebooks
src/           Reusable Python modules
sql/           Database schemas and analytical queries
powerbi/       Power BI reports and screenshots
docs/          Project documentation
tests/         Data and transformation tests
```

## Data Sources

- [Alternative Fuels Data Center (AFDC)](https://afdc.energy.gov/data_download/new)
- [CHARGED Research Dataset](https://github.com/IntelligentSystemsLab/CHARGED)

### Dataset Coverage

**AFDC — US Charging Infrastructure**
- Seven historical snapshots.
- Observation dates: January 20, 2020–January 20, 2026.
- 402,126 total records across all snapshots.
- Electric charging stations across the United States.

**CHARGED — Los Angeles Charging Operations**
- Ten CSV files.
- Observation period: April 1–September 30, 2023.
- 4,392 hourly observations per operational and weather time-series file.
- 229 geographically clustered sites and 506 chargers.

The datasets represent different geographic scopes and analytical granularities. They are maintained as separate analytical domains.

## Project Status

<badge>Phase 1 Completed</badge>

| Phase | Description | Status |
|---|---|---|
| 0 | Project Initialization & Environment Setup | Completed |
| 1 | Data Acquisition & Source Assessment | Completed |
| 2 | Exploratory Data Analysis | Upcoming |
| 3 | Data Quality, Cleaning & ETL Preparation | Upcoming |
| 4 | Database Engineering & SQL Analytics | Upcoming |
| 5 | Statistical & Business Analysis | Upcoming |
| 6 | Power BI Data Modelling & DAX | Upcoming |
| 7 | Power BI Dashboard Development | Upcoming |
| 8 | Business Insights & Recommendations | Upcoming |
| 9 | Quality Assurance & Reproducibility | Upcoming |
| 10 | Documentation & Portfolio Publication | Upcoming |

For detailed source characteristics, validation results, known issues, and data limitations, see [Data Source Assessment](docs/data_source_assessment.md).

## Disclaimer

Infrastructure inventory changes do not necessarily represent confirmed physical construction or closure. Charging activity metrics will be interpreted according to the available data granularity and definitions.

## Data Sources and Attribution

This project uses historical electric vehicle charging station data from the Alternative Fuels Data Center (AFDC), provided by the National Laboratory of the Rockies (NLR), operated by the Alliance for Energy Innovation, LLC, for the U.S. Department of Energy (DOE).

Source: https://afdc.energy.gov/data_download/new

The dataset is used for independent educational and analytical purposes, including data cleaning, exploratory data analysis, historical comparisons, and business intelligence reporting.

## Independent Project Disclaimer

This project is an independent analytical project and is not affiliated with, endorsed by, or officially associated with the U.S. Department of Energy, the National Laboratory of the Rockies, or the Alliance for Energy Innovation.

The source data is provided "AS IS". Analytical findings are based on the available data and the methodology implemented in this project. Historical differences in station records should not necessarily be interpreted as confirmed physical infrastructure construction or closure.