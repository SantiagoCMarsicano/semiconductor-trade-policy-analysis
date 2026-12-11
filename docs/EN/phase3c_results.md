# Phase 3C — Policy Intervention Analysis: Results

**English** | [Español](../ES/phase3c_results_ES.md)

**Project:** Semiconductors II — U.S.–China trade and technology rivalry and the global semiconductor market
**Status:** Final results record
**Companion documents:** `docs/EN/phase3c_protocol.md` (what was decided and why), `docs/EN/phase3c_economic_framework.md`
**Code and outputs:** `R/20_policy_intervention_models.R` → `output/tables/phase3/intervention20/`; figures from `R/21_policy_intervention_visualizations.R`

> **All results in this report are associations between historical periods. They are not causal effects of any trade or industrial policy.**

---

## Summary

- The global semiconductor market kept expanding after the first U.S. Section 301 tariffs: nominal sales rose from USD 468.8 billion in 2018 to USD 795.6 billion in 2025 (+69.7%), with pronounced cycles.
- China's annual share within China + AP Other remained broadly stable through 2021 and weakened moderately through 2024. This share pattern is distinct from the change in relative growth estimated by M0 from 2018Q3.
- The primary model (M0) estimates that the quarterly growth of the China / AP Other ratio fell by 0.0280 log points after 2018Q3, equivalent to about **−10.6% per year** relative to the pre-event path (nominal 95% CI: −20.7% to +0.8%; HAC(1) p = 0.067). **The null hypothesis of no change is not rejected at the 5% level, and the evidence is inconclusive.**
- The point estimates indicate that the relative slowdown comes mainly from weaker growth in sales to China, not from faster growth in the rest of Asia Pacific. The component estimates are imprecise.
- The sign and size of the estimate are stable across sensitivities; its statistical significance is not.

---

## 1. Research objective

**Question.** Did the growth of semiconductor sales shipped to China, relative to the rest of Asia Pacific, change after the start of the U.S.–China trade conflict?

**Event date.** 2018Q3, the quarter in which the first round of Section 301 tariffs on Chinese imports took effect (6 July 2018). The date is institutional, not estimated. The design is retrospective: the date, the models and the M1 window were defined with knowledge of later events and of results from earlier project phases (protocol, section 8).

**Primary hypothesis.** The null is that the quarterly growth rate of the China / AP Other sales ratio did not change from 2018Q3. The alternative is that it changed; the economic expectation is a slowdown.

**Wider context.** The project also asks whether the trade and technology rivalry coincided with changes in the global market. This report documents that context descriptively. It does not test whether policies caused it.

## 2. Data and methodology

### 2.1 Data

- **Outcome series:** quarterly sales for China and Asia Pacific Other from the harmonised SIA series (`SIA_vintage12m`), in current USD billions. "China" follows the project's economic framework and includes mainland China, Hong Kong and Macao; "AP Other" is the rest of the WSTS Asia Pacific region.
- **Regional definition:** WSTS assigns sales to the **shipment destination** specified for the end customer, distributor or consignee. It is not the billing address, the place of production or necessarily the place of final use.
- **Vintage:** 2015–2024 use the `plus_12_months` vintage; 2025 is a first release with a different revision horizon. 2025 is excluded from the primary sample.
- **Context series:** annual WSTS regional and worldwide sales, 2010–2025.
- **Reconciliation:** China + AP Other matches the WSTS Asia Pacific region within ±0.05 in 2015–2022 and 2024. Differences remain in 2023 (+0.44) and 2025 (−2.02); the cause is unresolved.

### 2.2 Specification

- `y = log(China / AP Other)`, the logit of China's share within China + AP Other; `dy` is its quarterly first difference.
- Primary sample: 39 quarterly changes (2015Q2–2024Q4), 13 before and 26 from 2018Q3.
- **M0 (primary):** `dy ~ season + D`, with `D = 1` from 2018Q3. The coefficient is a sustained change in quarterly growth; annualised effect = `100·expm1(4β)`.
- **M1 (secondary):** `dy ~ season + transition`, with weight 0.25 in each of 2018Q3–2019Q2. The coefficient is the total permanent level shift in the log ratio, spread over four quarters; effect = `100·expm1(b)`. The window is a stylised representation of the 2018–2019 tariff escalation.
- **Growth decomposition (interpretative only):** M0's specification applied separately to the log differences of sales to China and to AP Other. Because `dy = Δlog China − Δlog AP Other` and the regressors are identical, the coefficients subtract exactly to M0's. No confirmatory tests are drawn from these regressions.
- **Estimation and inference:** OLS without autoregressive terms; Newey–West HAC(1) standard errors with a t distribution (primary). Sensitivities: classical, HC3 and HAC(4) errors; start in 2018Q4; a COVID indicator for 2020Q1–Q2; an extension to 2025 with first-release data; and an exploratory break from 2022Q4 (no p-value).

### 2.3 Size and power calibration (script 20, stage 1)

- The minimum detectable effect (80% power) is β = −0.0486 per quarter (about −17.7% per year) with full-sample residual variability, and −0.0418 (−15.4% per year) with pre-event variability.
- HAC(1) over-rejects mildly with uncorrelated errors (6.1–6.5% rejection at a 5% nominal level), is close to nominal with ρ = −0.1 (5.1–5.5%) and over-rejects strongly with ρ = +0.3 (11.9–12.8%). The classical test is close to nominal with uncorrelated errors (4.8–4.9%), conservative with ρ = −0.1 (3.2–3.8%) and strongly over-rejecting with ρ = +0.3 (13.2–14.7%). The p-values below are therefore nominal.
- The protocol anticipated that an effect of the size later observed would be below the minimum detectable effect, so that a failure to reject would be inconclusive.

### 2.4 Governance record

- 2026-12-09: calibration stage executed; size, power and null-model diagnostics recorded in the protocol (sections 5 and 5.5).
- 2026-12-10: the estimation stage was executed with `SEMICON_S20_APPROVED = "yes"`. The protocol was completed as an archival record after the estimation, incorporating the review clarifications without changing the specification.
- The protocol was added to the repository after estimation. The execution was run locally on 10 December 2026 with `SEMICON_S20_APPROVED = "yes"`; the author’s console confirms successful completion. No contemporaneous dated signature, protocol hash or record of the exact protocol version available at execution was retained. This closing record does not reconstruct a retroactive approval or change the specification.
- Information known before the protocol was frozen (earlier break results, descriptive tables 01–03, residual diagnostics, and that M0 was chosen as primary before the last descriptive tables) is listed in protocol section 8.

## 3. Descriptive evidence

### 3.1 The world market kept growing

| Year | Worldwide sales (USD bn) | Annual growth |
|---|---|---|
| 2018 | 468.78 | +13.72% |
| 2019 | 412.31 | −12.05% |
| 2020 | 440.39 | +6.81% |
| 2021 | 555.89 | +26.23% |
| 2022 | 574.08 | +3.27% |
| 2023 | 526.89 | −8.22% |
| 2024 | 630.55 | +19.67% |
| 2025 | 795.64 | +26.18% |

Nominal sales grew about 69.7% between 2018 and 2025, with sharp contractions in 2019 and 2023. The series is nominal and the upswings contain price and product-mix effects. *(Figure 1.)*

### 3.2 Regional redistribution

Asia Pacific's share of worldwide sales peaked at approximately 62.5% in 2019. Between 2021 and 2024, its share fell from 61.70% to 53.51% (−8.19 pp), while the Americas share rose from 21.85% to 30.94% (+9.09 pp); Europe fell from 8.59% to 8.13% (−0.46 pp), and Japan from 7.86% to 7.41% (−0.45 pp). Because WSTS assigns sales by shipment destination, these figures describe where chips are sent. They are not production locations and do not provide evidence about the effects of industrial policy. *(Figure 2.)*

### 3.3 China's position within China + AP Other

| Year | China (USD bn) | AP Other (USD bn) | China's share |
|---|---|---|---|
| 2015 | 98.58 | 102.51 | 49.02% |
| 2016 | 107.64 | 100.71 | 51.66% |
| 2017 | 131.49 | 117.33 | 52.85% |
| 2018 | 158.46 | 124.41 | 56.02% |
| 2019 | 144.48 | 113.40 | 56.03% |
| 2020 | 151.47 | 119.52 | 55.90% |
| 2021 | 192.48 | 150.51 | 56.12% |
| 2022 | 180.48 | 150.45 | 54.54% |
| 2023 | 155.13 | 135.30 | 53.41% |
| 2024 | 185.10 | 152.34 | 54.85% |
| 2025* | 217.89 | 219.84 | 49.78% |

\* First release; revision horizon differs from the other years.

Three descriptive moments can be distinguished. They are readings of the data, not demonstrated structural breaks, and they were formulated after seeing the annual series:

1. **2015–2018, relative expansion.** China's share rose 7.00 pp. Cumulative growth was +60.7% for China and +21.4% for AP Other (compound annual rates of about 17.1% and 6.7%).
2. **2018–2021, stabilisation.** The share moved from 56.02% to 56.12%. Compound annual growth was about 6.7% for China and 6.6% for AP Other.
3. **From 2022, relative weakening.** The annual maximum is 2021; the share fell to 54.54% in 2022 and 54.85% in 2024 (−1.26 pp relative to 2021).

For 2018–2024 as a whole, China grew 16.8% (about 2.6% per year) and AP Other 22.5% (about 3.4% per year); the difference arises mainly in 2022–2024 and depends on the selected end year. The change in relative growth estimated by M0, however, begins around 2018Q3: the model-implied annual growth rate of the ratio shifts from about +10.3% before the event to about −1.4% after it. It should not be described as a change that only became visible after 2021.

**2025.** Both markets expanded: sales to China rose 17.7% and to AP Other 44.3%, and China's share fell 5.08 pp to 49.78%. The fall reflects AP Other growing faster, not a contraction of sales to China. The figures are first release. The growth of AP Other is **not attributed** here to memory, to artificial intelligence or to any other factor; testing that would require product-level data that this phase does not use. *(Figure 3.)*

## 4. Primary intervention model (M0)

| | Estimate | Std. error (HAC(1)) | t (34 df) | p-value | 95% CI |
|---|---|---|---|---|---|
| β (change in quarterly growth) | −0.02803 | 0.01479 | −1.895 | 0.0667 | [−0.0581, +0.0020] |
| Annualised change in the ratio | −10.61% | | | | [−20.73%, +0.82%] |

**Reading.**

- Relative to the pre-event growth path, the annual growth factor of the China / AP Other ratio is estimated to be about 10.6% lower each year (4β = −0.112 in logs, a factor of about 0.894). The 95% interval is almost entirely negative, but it includes zero.
- Expressed as growth rates, and with equal-weighted seasons, the model implies the ratio growing about **10.3% per year before 2018Q3 and falling about 1.4% per year after it**. This is consistent with the descriptive annual rates in section 3.
- The p-value is nominal: HAC(1) over-rejects mildly with uncorrelated errors (section 2.3). The null is **not rejected at the 5% level**.
- A failure to reject does not mean no change: the protocol sets the conclusion on the estimate and its interval. The size of the estimate is of the same order as the descriptive differential that the protocol had recorded (about −0.025 per quarter), and below the minimum detectable effect.

## 5. Secondary intervention model (M1)

| Inference | Level shift b | Std. error | p-value | Total level shift (95% CI) |
|---|---|---|---|---|
| HAC(1) | −0.0372 | 0.1045 | 0.724 | −3.65% [−22.09%, +19.14%] |
| Classical | −0.0372 | 0.1057 | 0.727 | [−22.27%, +19.43%] |
| HC3 | −0.0372 | 0.1759 | 0.834 | [−32.62%, +37.75%] |
| HAC(4) | −0.0372 | 0.0693 | 0.595 | [−16.31%, +10.91%] |

M1 finds no evidence of a level shift concentrated in 2018Q3–2019Q2, but its intervals are very wide and do not exclude shifts of roughly ±20%. It is essentially uninformative about a concentrated reallocation. The sample is too short to discriminate between a gradual change in growth (M0) and a concentrated level shift (M1).

## 6. Growth decomposition

| Series | β | Std. error (HAC(1)) | 95% CI | Annualised change |
|---|---|---|---|---|
| Ratio (= M0) | −0.02803 | 0.01479 | [−0.0581, +0.0020] | −10.61% [−20.73%, +0.82%] |
| China | −0.03431 | 0.02156 | [−0.0781, +0.0095] | −12.83% [−26.84%, +3.87%] |
| AP Other | −0.00629 | 0.01868 | [−0.0443, +0.0317] | −2.48% [−16.22%, +13.51%] |

The two component coefficients subtract exactly to M0's, term by term (intercept, the three seasonal coefficients and the post-2018Q3 coefficient).

Model-implied growth rates, with equal-weighted seasons (calculated from the stored coefficients):

| Series | Before 2018Q3 | From 2018Q3 |
|---|---|---|
| Ratio China / AP Other | ≈ +10.3% per year | ≈ −1.4% per year |
| China | ≈ +17.0% per year | ≈ +2.0% per year |
| AP Other | ≈ +6.1% per year | ≈ +3.5% per year |

**Reading.** The point estimates attribute most of the relative slowdown to China, while sales to AP Other did not accelerate (they decelerated slightly). Each component interval includes zero, so the attribution is suggestive, not conclusive. AP Other also absorbs the global cycle, so China's own coefficient mixes common and China-specific movements. *(Figure 4.)*

## 7. Robustness and diagnostics

### 7.1 Sensitivities of M0

| Variant | β | p-value | Annualised change (95% CI) |
|---|---|---|---|
| HAC(1), primary | −0.0280 | 0.067 | −10.6% [−20.7%, +0.8%] |
| Classical | −0.0280 | 0.097 | −10.6% [−21.8%, +2.2%] |
| HC3 | −0.0280 | 0.110 | −10.6% [−22.2%, +2.7%] |
| HAC(4) | −0.0280 | 0.013 | −10.6% [−18.1%, −2.5%] |
| Start in 2018Q4 (`M0_2018Q4`) | −0.0304 | 0.045 | −11.5% [−21.4%, −0.3%] |
| COVID indicator (`M0_COVID_block`; 33 df) | −0.0292 | 0.062 | −11.0% [−21.3%, +0.6%] |
| Extension to 2025 (`M0_extension_2025_mixed_boundary`; n = 43) | −0.0369 | 0.023 | −13.7% [−23.9%, −2.2%] |
| Exploratory break from 2022Q4 (no p-value) | −0.0070 | NA | −2.7% [−14.9%, +11.2%] |

- The estimate is stable in sign and size (β between −0.028 and −0.037), but its significance depends on the error method and on small changes to the sample, ranging from p = 0.013 to p = 0.110.
- HAC(4) with 39 observations tends to understate standard errors, so it is not read as support for the primary result.
- The 2025 extension is dominated by that year's first-release data, where AP Other grew 44% (section 3.3).
- No variant was chosen after seeing the results; the primary specification remains M0 from 2018Q3 with HAC(1).
- *(Figure 5.)*

### 7.2 Sensitivity to the break date (exploratory)

| Rank | Quarter | β | \|t\| |
|---|---|---|---|
| 1 | 2018Q4 | −0.0304 | 2.08 |
| 2 | **2018Q3 (event)** | −0.0280 | 1.89 |
| 3 | 2020Q3 | −0.0229 | 1.58 |
| 4 | 2020Q1 | −0.0224 | 1.52 |
| 5 | 2017Q2 | −0.0241 | 1.49 |

- The profile covers 24 dates (2017Q2–2023Q1). The event date ranks second; the maximum is the following quarter, which is also where the lowest residual of the seasonal null model lies.
- All β are negative from 2017Q2 to 2022Q4 and decay to about zero in 2023Q1. The |t| values differ little across 2018Q3, 2018Q4 and the 2020 quarters, so **the date is not sharply identified**.
- For dates other than 2018Q3, the comparison windows contain the real event, so this is a break-date scan, not a clean placebo test. A maximum |t| of 2.08 over 24 correlated dates is unremarkable, since thresholds for a break at an unknown date are well above 1.96.
- The p = 0.045 of `M0_2018Q4` is the maximum of this profile and is not treated as a finding. *(Figure 6.)*

### 7.3 Residual diagnostics

- **Seasonal null model (no D):** R² = 0.348; residual standard deviation 0.04942; autocorrelations at lags 1–12 between −0.154 and +0.172, all inside the 95% bands; Ljung–Box p = 0.772 (4 lags) and 0.886 (8 lags).
- **M0:** R² = 0.400; residual standard deviation 0.0481; lag-1 autocorrelation −0.207 (inside the band); Ljung–Box p = 0.662 (8 lags); maximum leverage 0.163; this statistic alone does not rule out influential observations.
- No clear evidence of residual dependence was found. With 39 observations, however, the diagnostics cannot rule out large autocorrelations with certainty or identify the true error process. The lowest residual of the null model is in 2018Q4 and is recorded only as a descriptive observation.

## 8. Illustrative scenarios

Quarterly share of China within China + AP Other at 2024Q4:

| Scenario | Final share | Difference vs. observed |
|---|---|---|
| Pre-event seasonal extrapolation (model estimated on the 13 pre-event observations only) | 73.68% | +19.13 pp |
| Zero relative growth after 2018Q2 | 56.84% | +2.28 pp |
| M0 reference path (D = 0) | 71.33% | +16.77 pp |
| Observed | 54.55% | 0.00 pp |

**M0-implied reference path** (M0 with D = 0, using seasonal coefficients estimated on all 39 observations): the reference path ends at **71.33%**, compared with **54.55%** for the fitted path. The fitted-minus-reference difference is **−16.77 percentage points**. This is a different path from the first scenario and is reported separately.

**These are not counterfactuals and not losses attributable to any policy.** The first scenario extrapolates the growth of 13 quarters across 26, which is implausible for a share bounded by 100%; it illustrates a mechanical continuation, not a prediction. The second scenario shows how little the observed share differs from a constant ratio since 2018Q2. *(Figure 7.)*

## 9. Economic interpretation

1. **A slowdown in China's relative growth is associated with the period after 2018Q3.** The ratio of sales shipped to China to those shipped to the rest of Asia Pacific went from rapid growth to roughly flat. The size of the estimate (about −10.6% per year) is economically relevant, but it is not statistically conclusive.
2. **Mostly China's own dynamics.** The point estimates show a clear slowdown in sales to China and little change in AP Other. Because AP Other also reflects the global cycle and possible diversion of assembly, this is a suggestive decomposition and not a causal one.
3. **The market as a whole did not shrink.** Worldwide nominal sales rose about 70% between 2018 and 2025. The changes documented here concern the geographic composition of sales more than their size.
4. **The regional shift towards the Americas is a separate, descriptive fact.** WSTS regions are shipment destinations, and this report makes no claim about its drivers, which may include demand cycles and product mix. Whether industrial policy contributed cannot be answered with these data.
5. **Alternative explanations are not excluded.** These include the global memory and demand cycles, the COVID period, the 2020 stockpiling linked to restrictions on Huawei, trade diversion within Asia Pacific, price effects in nominal data and revisions of first-release data.

## 10. Limitations and conclusions

**Limitations**

- Small sample: 13 pre-event and 26 post-event quarterly changes; limited power (minimum detectable effect about −15% to −18% per year).
- Retrospective design; possible anticipation effects within the pre-event period.
- The date is not sharply identified (section 7.2), and significance depends on the inference method.
- AP Other is not a clean comparison group: it can be affected by the same trade escalation and by the global cycle.
- Nominal series; shipment-destination regions, not production or final consumption.
- A single observation (2018Q4) is the lowest residual of the null model; it is only recorded.
- All results are historical associations and cannot be read as causal.

**Conclusions**

The U.S.–China trade and technology rivalry coincides in time with a slowdown in the relative growth of semiconductor sales shipped to China, within a global market that kept expanding in nominal terms. The estimated slowdown (about −10.6% per year in the China / AP Other ratio) comes mainly from weaker growth in sales to China, according to the point estimates. The statistical evidence of the primary model is inconclusive (p = 0.067, nominal 95% CI −20.7% to +0.8%), its significance is sensitive to the inference procedure, and the design does not allow causal claims.

---

## Reproducibility

- Script: `R/20_policy_intervention_models.R`, stages `calibration` and `estimation` (seed 20261128 for the simulations).
- Outputs: `output/tables/phase3/intervention20/` — `01_world_regional_context.csv`, `02_china_annual_context.csv`, `03_quarterly_china_series.csv`, `04_analytical_mde.csv`, `05_power_and_size.csv`, `06_growth_decomposition.csv`, `07_intervention_results.csv`, `08_date_sensitivity_profile.csv`, `09_residual_diagnostics.csv`, `10_illustrative_share_paths.csv`, `11_economic_scenarios.csv`, `12_m0_share_translation.csv`, `13_model_coefficients.csv`.
- Figures: `R/21_policy_intervention_visualizations.R` → `output/figures/EN/phase3/intervention21/`. The script reads script 20's outputs and estimates nothing.

## Sources

- WSTS, *Product Classification 2021* (definition of regions): https://www.semiconductors.org/wp-content/uploads/2021/02/Product_Classification_2021.pdf
- SIA, *Semiconductor Market Data*: https://www.semiconductors.org/data-resources/market-data/
- USTR, Notice of Action, 83 FR 28710 (20 June 2018), Section 301 List 1, effective 6 July 2018: https://www.govinfo.gov/content/pkg/FR-2018-06-20/html/2018-13248.htm
- USTR, Section 301 actions of 23 August 2018 (83 FR 40823), 21 September 2018 (83 FR 47974) and the modification of 9 May 2019 (84 FR 20459), as summarised in the Federal Register, 6 May 2026: https://www.federalregister.gov/documents/2026/05/06/2026-08806/initiation-of-second-four-year-review-process-chinas-acts-policies-and-practices-related-to
