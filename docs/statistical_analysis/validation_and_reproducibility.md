# Phase 5.8 — Validation, Reconciliation, and Reproducibility

## 1. Purpose

This document records cross-checks between Phase 5 findings, Phase 4 analytical views, source validation, notebook outputs, and repository readiness.

Phase 4 validation confirms that the seven analytical views passed their relevant structural and metric checks. It does not independently validate every Phase 5 statistic or prove notebook reproducibility.

## 2. Reconciliation register

| Area | Result | Status |
|---|---|---|
| AFDC annual inventory counts | 2020–2026 counts match consolidated project evidence | Reconciled/documented |
| AFDC growth and CAGR | +57,129; +208.43%; CAGR 20.65% | Arithmetic reconciled |
| California 2026 share | 24.09% of 84,500 state-coded records; 24.08% of 84,538 national records | Denominator clarified |
| AFDC state Gini series | Values documented; exact source calculation not inspected in this pass | Historical documented |
| AFDC equipment composition | 2020/2026 endpoint shares documented; exact calculation provenance pending | Historical documented |
| CHARGED energy/duration totals | Reconcile with Phase 4 source-to-view validation | View-reconciled |
| Top-5/top-10/top-20 energy shares | 18.32%, 27.44%, 38.77% | View-reconciled |
| Site 33 and five zero-activity sites | Consistent across consolidated findings | Documented |
| Charger inventory | 506 unique chargers; all 229 site counts match | Source-validated |
| Earlier charger-count correlations | Earlier EDA used 450 count; exact input vector not reconciled | Pending recalculation |
| Monthly average daily energy | Six values reconcile with temporal view documentation | View-reconciled |
| Weekday/weekend | 3,120 weekday and 1,272 weekend site-hour observations; means 1,647.85 and 1,590.85 | Descriptive; significance not established |
| Hourly average range | 9.6224 and 5.0326 kWh per site-hour | Grain clarified |
| Weather aggregation | 4,392 timestamps and source-to-view aggregation | Phase 4 reconciled |
| Weather regression | Model outputs and diagnostics documented from notebook output | Rerun not confirmed |
| Phase 4 vs Phase 5.6 distances | Small numerical differences; exact formulas/inputs not reconciled | Pending |
| Spatial inference | Phase 4 and Phase 5 specifications differ | Separately documented |
| Clean-kernel execution | No successful clean-kernel rerun evidence available | Not confirmed |
| Git commit/push | Not performed or confirmed in this documentation pass | Not confirmed |

## 3. Charger-count discrepancy

The validated source assessment reports:
- 506 charger records.
- 506 unique charger IDs.
- No duplicate charger IDs.
- No missing values.
- All 229 site-level charger counts match `sites.charger_num`.
- No orphan charger references.

An earlier EDA document reports 450 chargers across 229 sites and uses that figure in the charger-count distribution and correlation analysis. The reason for the 450 figure is not established. The 506 source count is authoritative for the infrastructure inventory. Recalculate the site-level correlations from the validated charger table before presenting them as final.

## 4. Spatial distance discrepancy

Phase 4 stored-distance results:
- Mean 0.9562 km
- Median 0.6343 km
- Minimum 0.0820 km
- Maximum 7.0475 km
- Standard deviation 0.9558 km

Phase 5.6 Haversine results:
- Mean 0.956231 km
- Median 0.635277 km
- Minimum 0.081918 km
- Maximum 7.061318 km

The results are close but not identical. The exact distance generation formula and coordinate inputs for both calculation paths have not been established in the available records. Preserve separate labels and do not combine the distributions until the methods are reconciled.

## 5. Spatial inference specification difference

Earlier EDA reported zero local energy sites surviving BH FDR correction. Phase 5.6 reports four FDR-significant local sites using log energy and symmetrized KNN k=8. These are not automatically contradictory: the transformation, neighbor construction, weighting, permutation count, and multiple-testing setup can change results. Preserve the exact specification with each result.

## 6. Notebook inspection and reproducibility

The single Phase 5 notebook is `07_afdc_infrastructure_statistical_analysis.ipynb` (uploaded filename included a duplicate suffix in the local attachment).

Inspection found 54 cells:
- Cells 1–14: CHARGED anomaly investigation.
- Cells 15–37: CHARGED weather regression.
- Cells 38–54: CHARGED spatial analysis.

The notebook contains saved outputs for weather and spatial analysis. It does not contain the AFDC statistical analysis section. AFDC findings therefore remain documented historical results whose calculation provenance must be traced to SQL or other retained calculation outputs; this is not evidence of a missing second Phase 5 notebook.

The notebook was inspected, but a clean-kernel execution was not confirmed. Saved outputs are not proof of reproducibility. Before claiming reproducibility, restart the kernel and execute the notebook from top to bottom in the documented environment.

## 7. Documentation and repository publication checklist

- [x] Consolidate Phase 5 scope and workstreams.
- [x] Document AFDC, CHARGED operational, temporal, weather, and spatial findings.
- [x] Distinguish analytical grains and denominators.
- [x] Record known data-quality and interpretation safeguards.
- [x] Record unresolved discrepancies without silently reconciling them.
- [ ] Confirm notebook clean-kernel execution.
- [ ] Confirm all source SQL/Python assets and dependencies are present in the repository.
- [ ] Confirm charts have accessible numerical source data.
- [ ] Commit Phase 5 documentation to Git.
- [ ] Push the commit to the intended remote branch.
- [ ] Verify remote commit hash and repository contents.

## 8. Phase closure recommendation

The Phase 5 documentation work is consolidated and ready for repository review. Phase 5 may be treated as **analysis/documentation complete with explicit verification caveats** if the project owner accepts that clean-kernel reproducibility and some source-level calculations remain unverified.

Do not state that the notebook rerun passed or that Git push succeeded until those actions have been completed and verified.
