**English** | [Español](README_ES.md)

# Semiconductors II

**Trade policy, technology rivalry and the global semiconductor market (2010–2025)**

An applied-econometrics research project examining the evolution of the global semiconductor market, the regional distribution of shipment destinations, and China's relative position within Asia Pacific during the U.S.–China trade and technology rivalry.

The project combines data construction and validation, time-series analysis, institutional policy research, intervention models, and integration and cointegration diagnostics in R.

[Full report in English (PDF)](reports/EN/Semiconductors_II_Final_Report.pdf) · [Informe final en español (PDF)](reports/ES/Semiconductores_II_Informe_Final.pdf)

## Research question

To what extent did the U.S.–China trade and technology rivalry coincide with changes in semiconductor-sales growth and in the geographic distribution of shipment destinations?

The analysis documents historical patterns and statistical associations. It does not identify causal effects of individual trade or industrial policies.

## Key findings

| Dimension | Main result |
|---|---|
| Global market | Nominal worldwide sales rose from USD 468.8 billion in 2018 to USD 795.6 billion in 2025 (+69.7%). |
| Regional distribution | Asia Pacific's share peaked at approximately 62.5% in 2019, then fell from 61.7% in 2021 to 53.5% in 2024. The Americas gained about 9.1 percentage points over 2021–2024. |
| China's relative position | China's share within China + Asia Pacific Other rose from 49.0% in 2015 to 56.0% in 2018 and 56.1% in 2021, before easing to 54.9% in 2024. The 2025 first-release figure is 49.8% and has a different revision horizon. |
| Structural breaks | The quarterly search with seasonal controls and autoregressive dynamics did not confirm the initial evidence of a growth break in late 2018. |
| Intervention model | M0 estimates that the annual growth factor of the China / AP Other ratio was 10.6% lower from 2018Q3 onward (nominal 95% CI: −20.7% to +0.8%; HAC(1) p = 0.0667). The null is not rejected at 5%. |
| Long-run relationship | With 40 quarterly observations, the tests provide insufficient evidence of cointegration, both for the fixed (1, −1) vector and for an estimated Engle–Granger vector (bootstrap p = 0.4265). |

WSTS regional sales are assigned by **shipment destination** (customer, distributor or consignee), not by billing address or production location. The category “China” includes mainland China, Hong Kong and Macao. “Asia Pacific Other” (AP Other) covers the remainder of the WSTS Asia Pacific region.

## Data and methods

| Source | Coverage and role |
|---|---|
| [WSTS](https://www.wsts.org/) | Worldwide and regional semiconductor sales, 2010–2025. |
| [SIA](https://www.semiconductors.org/data-resources/market-data/) | China and Asia Pacific Other series, 2015–2025; the main quarterly sample through 2024 uses a consistent 12-month revision horizon. |
| Official policy documents | Sourced chronology of trade, technology and industrial-policy measures, primarily 2014–2026. |

**Tools:** R, `ggplot2`, `strucchange`, `tseries`, `sandwich`, Git and GitHub.

The main sample for China and AP Other covers 40 quarters (2015Q1–2024Q4). I multiplied each quarter-end three-month moving average by three to obtain non-overlapping quarterly totals, yielding 39 quarterly changes.

- **Structural breaks.** I tested for changes in growth using a supF test with iid and wild bootstrap inference (399 replications per scheme) and Holm’s adjustment across the three main tests.
- **Intervention.** I used 2018Q3 as the reference date because the first Section 301 tariffs took effect that quarter. I used Monte Carlo simulations to assess test size and power and Newey–West HAC standard errors with one lag for the main inference.
- **Long-run relationship.** I used seasonal ADF tests with a residual bootstrap (999 replications) and an Engle–Granger test with a paired-innovation VAR-sieve bootstrap (1,999 replications).

## Research stages

| Stage | Scope | Status |
|---|---|---|
| 1 — Data construction | Extraction, harmonisation and validation | Complete |
| 2 — Exploratory analysis | Market growth, regional shares, seasonality and time-series diagnostics | Complete |
| 3A — Structural breaks | Breakpoint analysis, Monte Carlo reassessment and bootstrap inference | Complete; the quarterly reassessment did not corroborate the initial late-2018 growth-break findings. |
| 3B — Policy chronology | Documented chronology of trade, industrial and technology policies | Complete |
| 3C — Intervention analysis | Power calibration, intervention models, growth decomposition and sensitivity analysis | Complete; evidence is inconclusive and does not support causal attribution. |
| 4 — Integration and cointegration | Integration diagnostics, fixed-vector test and Engle–Granger test | Complete; insufficient evidence of cointegration. |
| 5 — Synthesis | Integrated findings, limitations and conclusions | Complete |

## Research documentation

- [Research design](docs/EN/research_design.md)
- [Phase 3B policy timeline](docs/EN/phase3b_timeline_guide.md) and [source registry](data/manual/phase3b_source_registry.csv)
- [Phase 3C economic framework](docs/EN/phase3c_economic_framework.md)
- [Phase 3C protocol](docs/EN/phase3c_protocol.md) and [results](docs/EN/phase3c_results.md)
- [Phase 4–5 synthesis](docs/EN/phase5_synthesis.md)
- [External trade-data sources backlog](docs/EN/trade_data_sources_backlog.md)
- [Preliminary report — Phases 1–2 (English)](docs/EN/Semiconductors_II_Preliminary_Report_Phases_1_and_2.pdf) · [Spanish version](docs/ES/Semiconductores_II_Informe_Preliminar_Fases_1_y_2.pdf)

## Code and reproducibility

```text
R/                  Data-processing, econometric and visualisation scripts
data/processed/     Harmonised market series used in the analysis
data/manual/        Policy-event registry and source metadata
docs/               Research design, chronology, protocols and preliminary reports
output/tables/      Validation, diagnostics and model results
output/figures/     Exploratory and research figures
reports/            Final reports in English (EN/) and Spanish (ES/)
```

Final-stage scripts:

- `R/20_policy_intervention_models.R` — Phase 3C calibration and estimation.
- `R/21_policy_intervention_visualizations.R` — Phase 3C figures; reads saved tables and does not re-estimate models.
- `R/22_integration_diagnostics.R` — Phase 4 integration diagnostics.
- `R/23_engle_granger_cointegration.R` — bootstrap Engle–Granger residual test.

Run scripts from the repository root. Recorded tables, figures and session metadata are retained under `output/`. Full end-to-end reproduction from a clean clone has not been independently verified; the methodological documents describe the recorded workflow and its limitations.

## Limitations

The analysis uses nominal aggregate sales, a short quarterly sample and a retrospective intervention design. Asia Pacific Other is not an untreated control group. Regional sales describe shipment destinations, not production or final consumption. The integration tests have limited power with 40 observations. Results are historical associations, not identified causal policy effects.

---

**Author:** Santiago Castillo Marsicano  
**Status:** completed in December 2026. Reports and figures are available in English and Spanish.
