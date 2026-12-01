# Statistical Analysis Plan

## Project: EV Charging Infrastructure & Operational Intelligence

**Phase:** 5 — Statistical & Business Analysis  
**Subphase:** 5.1.4 — Statistical Methodology and Execution Plan  
**Database:** PostgreSQL  
**Primary analytical environment:** Python  
**Significance level:** α = 0.05  
**Confidence level:** 95%

---

## 1. Purpose

This document establishes the statistical methodology for Phase 5.

The objective is to extend the exploratory findings from the AFDC and CHARGED datasets through appropriate statistical analysis, hypothesis testing, regression modelling, uncertainty estimation, and interpretation.

The analysis will:

- Reuse the seven validated PostgreSQL analytical views.
- Preserve the existing database architecture.
- Avoid repeating completed exploratory calculations without a clear analytical purpose.
- Apply methods appropriate to each dataset's grain and structure.
- Quantify uncertainty where statistical inference is appropriate.
- Distinguish statistical significance from practical significance.
- Document assumptions, diagnostics, and limitations.

No external datasets will be introduced in this phase.

## 2. Analytical datasets and units of analysis

| Dataset | Analytical source | Unit of analysis | Available observations |
|---|---|---|---:|
| AFDC annual inventory | `vw_afdc_annual_inventory` | Snapshot year | 7 |
| AFDC state inventory | `vw_afdc_state_inventory` | State × snapshot year | Varies by year |
| AFDC station details | `vw_afdc_station_details` | Station × snapshot year | 402,126 |
| CHARGED site performance | `vw_charged_site_performance` | Site | 229 |
| CHARGED temporal patterns | `vw_charged_temporal_patterns` | Temporal aggregation | 37 existing summary rows |
| CHARGED weather impact | `vw_charged_weather_impact` | Network-wide hour | 4,392 |
| CHARGED spatial intelligence | `vw_charged_spatial_intelligence` | Site | 229 |

### Dataset boundaries

**AFDC**
- United States.
- Annual snapshots from 2020–2026.
- Station-level inventory records.

**CHARGED**
- Los Angeles, California.
- April–September 2023.
- 229 dataset-generated sites.
- 4,392 hourly timestamps.
- 183 local calendar days.
- Local timezone: `America/Los_Angeles`.

The AFDC and CHARGED datasets represent different geographic populations and analytical purposes. Their metrics will not be directly combined.

## 3. General statistical standards

### 3.1 Significance and uncertainty

- Significance level: α = 0.05.
- Confidence intervals: 95%.
- Report exact p-values where practical.
- Report effect sizes alongside statistical significance.
- Apply multiple-comparison corrections where appropriate.
- Do not interpret a statistically significant result as automatically business-relevant.

### 3.2 Distribution assessment

Before selecting statistical methods, inspect:

- Mean and median.
- Standard deviation and interquartile range.
- Minimum, maximum, and percentiles.
- Skewness and distribution shape.
- Missing values.
- Zero values.
- Potentially influential observations.

Use histograms, boxplots, density plots, and Q-Q plots where appropriate.

### 3.3 Statistical inference boundaries

The datasets represent defined inventory snapshots and a defined operational observation period.

Consequently, inferential results will primarily describe the observed study populations and periods. P-values will not automatically establish generalizability to all US charging infrastructure or all Los Angeles charging operations.

---

## 4. Workstream A — AFDC infrastructure development and composition

### 4.1 Annual infrastructure development

**Research question:** How has recorded charging-station inventory changed between 2020 and 2026?

**Source:** `vw_afdc_annual_inventory`

**Variables:**
- Snapshot year.
- Annual station count.
- Previous-year station count.
- Net annual change.
- Year-over-year growth rate.

**Methods:**
1. Annual station inventory comparison.
2. Absolute annual change.
3. Year-over-year percentage growth.
4. Compound annual growth rate (CAGR).

CAGR:

\[
CAGR = \left(\frac{V_{2026}}{V_{2020}}\right)^{1/6}-1
\]

**Outputs:**
- Annual inventory trend.
- Annual growth table.
- CAGR.
- Interpretation of the largest and smallest annual changes.

**Statistical approach:** Descriptive longitudinal analysis. Conventional significance testing is not required for the seven annual inventory snapshots.

### 4.2 Geographic infrastructure concentration

**Research question:** How concentrated is recorded charging infrastructure across US states, and how has concentration changed?

**Source:** `vw_afdc_state_inventory`

**Variables:**
- Snapshot year.
- State code.
- Station count.
- State share.

**Methods:**
1. State rankings.
2. Top-5 and Top-10 inventory shares.
3. Lorenz curve.
4. Gini coefficient.
5. Year-to-year comparison of concentration indices.

The Gini coefficient will be calculated from state-level station counts.

**Important methodological decisions:**
- Define the geographic universe consistently across years.
- Include zero-count geographic units when constructing a comparable concentration measure.
- Document how territories and nonstandard state codes are treated.
- Preserve the distinction between state-coded inventory and total annual inventory.
- Report excluded or unclassified records.

**Outputs:**
- State ranking.
- Annual concentration metrics.
- Lorenz curves.
- Geographic concentration interpretation.

**Statistical approach:** Descriptive concentration analysis.

### 4.3 Equipment composition

**Research question:** How has reported charging equipment composition changed across annual snapshots?

**Source:** `vw_afdc_station_details`

**Variables:**
- Snapshot year.
- Level 1 EVSE count.
- Level 2 EVSE count.
- DC Fast EVSE count.
- Equipment reporting completeness.
- Derived equipment profile.

**Methods:**
- Annual equipment quantities.
- Equipment reporting coverage.
- Equipment profile distribution.
- Changes in reported equipment composition.

**Important:** NULL equipment counts will not be converted into zero without a defensible source-based reason. Changes in reporting completeness will be examined alongside changes in reported equipment quantities.

**Outputs:**
- Equipment composition charts.
- Reporting completeness table.
- Annual equipment profile comparison.

### 4.4 Station inventory stability

**Research question:** How stable are station identifiers across consecutive annual snapshots?

**Source:** `vw_afdc_station_details`

**Variables:**
- Station ID.
- Snapshot year.
- Station presence.
- Retained, newly recorded, or disappeared identifier classification.

**Methods:**
- Year-over-year identifier retention.
- Newly recorded IDs.
- Disappeared IDs.
- Net inventory change.

**Interpretation limitation:** These are changes in recorded identifiers. They do not independently establish physical station openings or closures.

---

## 5. Workstream B — CHARGED site-level operational performance

### 5.1 Energy distribution and concentration

**Research question:** How unevenly is recorded energy distributed across the 229 sites?

**Source:** `vw_charged_site_performance`

**Unit of analysis:** One site.

**Variables:**
- Site ID.
- Total observed energy.
- Total observed duration.
- Charger count.
- Energy per registered charger.
- Network energy share.

**Methods:**
1. Descriptive statistics.
2. Percentile analysis.
3. Distribution and skewness assessment.
4. Lorenz curve.
5. Gini coefficient.
6. Top-5, Top-10, and Top-20 concentration.
7. IQR-based outlier screening.

**Outputs:**
- Site energy distribution.
- Energy contribution ranking.
- Lorenz curve.
- Gini coefficient.
- Outlier screening results.

### 5.2 Charger count and total energy association

**Research question:** Is charger count associated with total site energy?

**Hypotheses:**

H0: There is no positive monotonic association between charger count and total site energy.

H1: There is a positive monotonic association between charger count and total site energy.

**Variables:**
- Independent variable: Charger count.
- Dependent variable: Total observed site energy.

**Methods:**

1. Scatterplot and distribution inspection.
2. Pearson correlation.
3. Spearman rank correlation.
4. 95% confidence interval for the correlation.
5. Simple regression.
6. Regression diagnostics.
7. Sensitivity analysis excluding Site 33.

**Regression considerations:**
- Examine whether the outcome is strongly right-skewed.
- Evaluate log transformation if appropriate.
- Inspect residuals and influential observations.
- Consider robust standard errors for heteroscedasticity.
- Report coefficients and confidence intervals.

**Important:** Correlation and regression describe association, not causal effects. Energy per registered charger is not a direct utilization measure.

### 5.3 Influential observations

Site 33 will remain in the primary analysis.

The analysis will compare:
- Results using all 229 sites.
- Results excluding Site 33 as a sensitivity analysis.

Exclusion will not be treated as data cleaning unless a verifiable data-quality problem is identified.

---

## 6. Workstream C — CHARGED temporal charging behavior

### 6.1 Hourly energy patterns

**Research question:** Does recorded network energy vary across hours of the day?

**Source:** `vw_charged_weather_impact` for network-hour aggregates.

**Unit of analysis:** Network-wide hourly observation.

**Outcome:** Total network energy per hour.

**Predictor:** Local hour of day.

**Methods:**
- Hourly descriptive statistics.
- Hour-of-day categorical regression.
- Joint test of hour effects.
- Adjusted pairwise comparisons where appropriate.
- Effect sizes and confidence intervals.

**Dependence considerations:**
- Observations are sequential in time.
- Account for temporal autocorrelation.
- Use HAC/Newey–West standard errors or an appropriate block-bootstrap approach.
- Do not treat 4,392 hourly observations as independent.

### 6.2 Weekday versus weekend

**Research question:** Does average daily network energy differ between weekdays and weekends?

**Hypotheses:**

H0: Mean daily network energy is equal between weekdays and weekends.

H1: Mean daily network energy differs between weekdays and weekends.

**Unit of analysis:** Network-wide local calendar day.

**Expected observations:** 183 daily observations, subject to validation.

**Outcome:** Total daily network energy.

**Predictor:** Weekday/weekend classification.

**Methods:**
1. Aggregate hourly network energy to daily energy.
2. Inspect group distributions and sample sizes.
3. Estimate the mean difference.
4. Fit an adjusted regression model.
5. Calculate a 95% confidence interval.
6. Account for temporal dependence.
7. Report standardized or interpretable effect size.

The model may include month indicators to account for differences across the six-month observation period.

### 6.3 Individual weekday comparison

**Research question:** Does mean daily network energy differ across the seven weekdays?

**Hypotheses:**

H0: Mean daily network energy is equal across all seven weekdays.

H1: At least one weekday has a different mean daily network energy.

**Unit of analysis:** Network-wide local calendar day.

**Predictor:** Categorical weekday.

**Methods:**
- Descriptive comparison of weekday means.
- Categorical regression.
- Joint Wald test of weekday effects.
- Adjusted pairwise comparisons.
- Holm correction for multiple comparisons.
- Confidence intervals and effect sizes.
- Temporal dependence adjustment.

### 6.4 Monthly energy trends

**Research question:** How does average daily network energy vary across April–September 2023?

**Unit of analysis:** Month, with daily observations retained for supporting analysis.

**Methods:**
- Monthly average daily energy.
- Monthly distribution of daily energy.
- Descriptive trend visualization.
- Month-to-month absolute and percentage changes.

Only six months are available. Therefore, conclusions will be limited to the observed period. No full-year seasonality claim or long-term trend inference will be made.

---

## 7. Workstream D — CHARGED weather and network energy relationships

### 7.1 Research question

Are weather variables associated with network-wide hourly energy after accounting for temporal patterns?

**Source:** `vw_charged_weather_impact`

**Unit of analysis:** One network-wide hourly observation.

**Expected observations:** 4,392.

**Outcome variable:**
- Total network energy per hour.

**Candidate explanatory variables:**
- Temperature.
- Precipitation.
- Wind speed.
- Cloud cover.

**Temporal controls:**
- Hour of day.
- Day of week.
- Month.

### 7.2 Hypotheses

H0: Weather variables have no statistically significant association with network energy after temporal adjustment.

H1: At least one weather variable has a statistically significant association with network energy after temporal adjustment.

### 7.3 Methodology

1. Inspect distributions and missingness.
2. Calculate Pearson and Spearman correlations as exploratory comparisons.
3. Examine predictor correlations.
4. Fit an initial multiple linear regression.
5. Include temporal control variables.
6. Calculate VIF to assess multicollinearity.
7. Inspect residuals and influential observations.
8. Evaluate heteroscedasticity and autocorrelation.
9. Apply HAC/Newey–West standard errors or an appropriate block-bootstrap procedure.
10. Report adjusted coefficients, confidence intervals, and model diagnostics.

### 7.4 Model specification

An initial model may take the following form:

\[
Energy_t =
\beta_0 +
\beta_1 Temperature_t +
\beta_2 Precipitation_t +
\beta_3 WindSpeed_t +
\beta_4 CloudCover_t +
\gamma Hour_t +
\delta Weekday_t +
\theta Month_t +
\epsilon_t
\]

Categorical variables will be represented using appropriate indicator variables.

The model specification may be refined after inspecting the distributions, collinearity, and residual diagnostics.

### 7.5 Interpretation limitations

- Weather relationships are observational.
- Temporal controls do not establish causality.
- The precipitation-positive group is substantially smaller than the zero-precipitation group.
- The dataset covers six months only.
- Correlated weather variables may complicate individual coefficient interpretation.

---

## 8. Workstream E — CHARGED spatial distribution

### 8.1 Nearest-neighbor distribution

**Research question:** How geographically isolated or clustered are the dataset's charging sites?

**Source:** `vw_charged_spatial_intelligence`

**Unit of analysis:** One site.

**Variables:**
- Site ID.
- Nearest-neighbor distance.
- Average neighbor distance.
- Neighbor counts within 1 km, 2 km, and 5 km.

**Methods:**
- Descriptive statistics.
- Distance percentiles.
- Distribution visualization.
- IQR-based outlier screening.
- Neighbor-count comparisons.

**Outputs:**
- Nearest-neighbor distribution.
- Distance percentiles.
- Potentially isolated site list.
- Local proximity summary.

### 8.2 Spatial autocorrelation

**Research question:** Is there evidence of spatial autocorrelation in site energy or charger counts?

**Hypotheses:**

H0: No global spatial autocorrelation exists.

H1: Global spatial autocorrelation exists.

**Methods:**
- Global Moran's I.
- Permutation-based significance assessment.
- Sensitivity analysis using documented spatial-weight definitions.
- Local spatial analysis where justified.
- Multiple-testing correction for local statistics.

Existing EDA results will serve as the baseline. Recalculation is justified only where a different spatial-weight specification, validation issue, or robustness question requires it.

### 8.3 Interpretation limitations

The 229 sites are dataset-generated virtual sites. Geographic proximity does not establish road accessibility, actual service coverage, unmet demand, or underserved status.

---

## 9. Diagnostics and methodological decision rules

| Analytical situation | Planned response |
|---|---|
| Strongly skewed outcome | Consider log transformation or robust methods |
| Influential observations | Inspect and conduct sensitivity analysis |
| Heteroscedastic residuals | Use robust standard errors |
| Temporal autocorrelation | Use HAC/Newey–West or block bootstrap |
| Multicollinearity | Inspect correlation matrix and VIF |
| Multiple comparisons | Apply Holm or another justified correction |
| Missing values | Document extent and handling; do not silently impute |
| Small or imbalanced groups | Report limitations and avoid overconfident inference |
| Nonlinear association | Inspect plots and consider appropriate nonlinear specification |

The final choice of test or model will be documented after the relevant data diagnostics.

---

## 10. Planned analytical tools

| Tool | Purpose |
|---|---|
| PostgreSQL | Data retrieval and aggregation |
| SQLAlchemy | Database connection |
| pandas | Data manipulation |
| NumPy | Numerical calculations |
| SciPy | Statistical tests and distributions |
| statsmodels | Regression, hypothesis tests, diagnostics |
| scikit-learn | Supporting analytical methods where appropriate |
| Matplotlib | Statistical visualization |
| Seaborn | Distribution and relationship visualization |
| GeoPandas | Spatial data handling and visualization |
| Jupyter Notebook | Reproducible analytical workflow |

Python will be introduced after the SQL-based analytical data preparation is confirmed.

---

## 11. Proposed execution order

| Order | Workstream | Planned notebook |
|---:|---|---|
| 1 | AFDC infrastructure analysis | `07_afdc_infrastructure_statistical_analysis.ipynb` |
| 2 | CHARGED site performance | `08_charged_operational_statistical_analysis.ipynb` |
| 3 | CHARGED temporal analysis | Included in operational analysis or a separate notebook if scope warrants |
| 4 | CHARGED weather regression | Included in operational analysis or a separate notebook if scope warrants |
| 5 | CHARGED spatial analysis | `09_charged_spatial_statistical_analysis.ipynb` |

The notebook structure may be refined as the analysis develops. Each notebook must preserve a clear separation between data preparation, exploratory diagnostics, statistical analysis, visualization, and interpretation.

---

## 12. Reporting requirements

Every major research question must document:

1. Business question.
2. Hypotheses, where applicable.
3. Dataset and unit of analysis.
4. Variables and sample size.
5. Descriptive statistics.
6. Distribution and assumption checks.
7. Statistical method and rationale.
8. Test statistic and p-value, where applicable.
9. Effect size.
10. Confidence interval.
11. Diagnostic results.
12. Business interpretation.
13. Limitations.

Statistical significance and business significance must be discussed separately.

---

## 13. Phase 5 completion criteria

Phase 5 will be considered complete when:

- All five analytical workstreams have been investigated.
- Relevant hypotheses have been evaluated.
- Statistical methods are appropriate to the data structure.
- Assumptions and model diagnostics are documented.
- Effect sizes and confidence intervals are reported where appropriate.
- Statistical and practical significance are distinguished.
- Results reconcile with the existing PostgreSQL analytical views.
- Visualizations support the findings.
- Business implications and limitations are documented.
- Analytical notebooks are reproducible.
- Phase 5 documentation is prepared for the project repository.

**End of Statistical Analysis Plan**