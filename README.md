# Semiconductors II

**Trade War, Technology Policy, and the Global Semiconductor Market**

An applied econometric research project exploring how U.S.–China trade and technology rivalry coincides with changes in semiconductor sales, market growth and geographic distribution.

Building on Semiconductors I, the project combines data engineering, time-series econometrics and policy research in R.

## Research question

To what extent is U.S.–China trade and technology rivalry associated with changes in the growth and geographic distribution of the global semiconductor market?

## Key findings

| Dimension | Result |
| --- | --- |
| Global market | Nominal semiconductor sales grew **69.7%** between 2018 and 2025. |
| Regional distribution | The Americas gained **9.1 percentage points** of global sales between 2021 and 2024. |
| China's relative position | Its share within China + Asia-Pacific Other rose from 49.0% in 2015 to 56.0% in 2018, before declining to 54.9% in 2024. |
| Policy-intervention model | From 2018Q3, the estimated annual growth factor of the China/AP Other sales ratio was **10.6% lower** than under the pre-event growth regime (nominal 95% CI: −20.7% to +0.8%; p = 0.067). |

The intervention model suggests that the relative slowdown reflects mainly weaker growth in sales to China rather than faster growth in the rest of Asia-Pacific. Statistical evidence remains inconclusive: the primary test does not reject no change at the 5% level, and significance is sensitive to the inference method.

![China and Asia-Pacific Other: model-implied growth and intervention estimates](output/figures/phase3/intervention21/fig04_growth_decomposition.png)

*Model-implied growth rates and nominal confidence intervals. Historical associations, not causal effects.*

## Data and tools

| Source | Coverage |
| --- | --- |
| [WSTS](https://www.wsts.org/) | Global and regional semiconductor sales, 2010–2025 |
| [SIA](https://www.semiconductors.org/data-resources/market-data/) | China and Asia-Pacific Other, 2015–2025; consistent revision horizon through 2024 |
| Official policy documents | Trade and technology policy chronology, primarily 2014–2026 |

**Tools:** R, `ggplot2`, `strucchange`, `tseries`, `sandwich`, Git and GitHub.

The sales series are expressed in current USD. Regions refer to shipment destinations, not production locations. The Americas region is not a U.S.-only series. The primary SIA sample excludes 2025 because its revision horizon differs.

## Research roadmap

| Phase | Scope | Status |
| --- | --- | --- |
| 1 — Data construction | Data extraction, harmonisation and validation | Complete |
| 2 — Exploratory analysis | Market growth, regional shares, seasonality and time-series diagnostics | Complete |
| 3A — Structural breaks | Bai–Perron analysis, Monte Carlo reassessment and bootstrap inference | Complete |
| 3B — Policy chronology | Sourced timeline of trade, industrial and technology policies | Complete |
| 3C — Intervention analysis | Seasonal regression models, power calibration, growth decomposition and sensitivity analysis | Analysis complete |
| 4 — Long-run dynamics | Focused assessment of integration and cointegration; error-correction modelling only if justified | Planned |
| 5 — Robustness and synthesis | Targeted robustness checks, competing explanations and final conclusions | Planned |

The quarterly reassessment in Phase 3A did not corroborate the original late-2018 trend-break findings. Phase 3C uses a documented policy date in a retrospective design, not an independent confirmation of those findings.

## Research outputs

- [Research design](docs/research_design.md)
- [Preliminary report — Phases 1 & 2 (English)](docs/Semiconductors_II_Preliminary_Report_Phases_1_and_2.pdf)
- [Preliminary report — Phases 1 & 2 (Spanish)](docs/Semiconductors_II_Informe_Preliminar_Fases_1_y_2.pdf)
- [Policy chronology](docs/phase3b_timeline_guide.md) and [source registry](data/manual/phase3b_source_registry.csv)
- [Phase 3C economic framework](docs/phase3c_economic_framework.md), [protocol](docs/phase3c_protocol.md) and [results](docs/phase3c_results.md)
- [Phase 3C tables](output/tables/phase3/intervention20/) and [figures](output/figures/phase3/intervention21/)

## Repository and reproducibility

```text
R/                  Data processing, econometric models and visualisations
data/processed/     Analysis-ready market series
data/manual/        Policy-event registry and supporting inputs
docs/               Research design, protocols and reports
output/tables/      Validation, diagnostics and model results
output/figures/     Exploratory and research figures
```

Run scripts from the repository root. The [intervention script](R/20_policy_intervention_models.R) separates calibration and estimation; its approval procedure is documented in the Phase 3C protocol. The [visualisation script](R/21_policy_intervention_visualizations.R) reads the resulting tables without re-estimating models.

Seeds and session metadata are retained for the recorded runs. Full end-to-end reproduction from a clean checkout remains to be verified; the detailed methodological documents record the remaining gaps.

## Limitations

The project uses nominal aggregate sales, a short quarterly sample and a retrospective intervention design. Asia-Pacific Other is not an untreated control group. The results therefore describe historical associations and do not identify causal policy effects.

---

**Author:** Santiago Castillo Marsicano  
**Status:** December 2026 — Phase 3 analysis complete; documentation and next-stage work in progress.
