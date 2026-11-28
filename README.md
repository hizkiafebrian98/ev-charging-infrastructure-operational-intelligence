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

## Project Status

Currently in development — Phase 0: Project Initialization & Environment Setup.

## Disclaimer

Infrastructure inventory changes do not necessarily represent confirmed physical construction or closure. Charging activity metrics will be interpreted according to the available data granularity and definitions.
