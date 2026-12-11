# Phase 3C protocol: intervention models (Script 20)

**English** | [Español](../ES/phase3c_protocol_ES.md)

**Project:** Semiconductors II
**Script:** `R/20_policy_intervention_models.R` (corrected version)
**Status:** Closing document; specifications from the working version are preserved.
**Date prepared:** 2026-12-10
**Calibration and null-model diagnostics:** local execution between 9 and 10 December 2026; results are reported in Section 5.
**Reference version:** Script 20 included in commit `5913c09`, according to the repository review reported by Claudio. No version identifier associated with the original execution was retained.
**Execution and approval record:** estimation was run locally on 10 December 2026 with the execution gate enabled. No approval record dated before that execution was retained; see Section 9.

> All results in this phase are **associations between historical periods, not causal effects**.

---

## 0. Decisions incorporated into this protocol

| # | Decision | Section |
|---|---|---|
| 1 | M0 is the primary model; M1 is complementary | 4 |
| 2 | Three-part descriptive reading: relative growth changes from 2018; the share is nearly stable through 2021 and weakens from 2022 | 7.2 |
| 3 | 2025 is interpreted as expansion in both markets, especially AP Other, with a different revision horizon | 7.3 |
| 4 | AP Other growth is not attributed to memory or AI | 7.3 |
| 5 | WSTS assigns sales by shipment destination, not billing address or production location | 2.2 |
| 6 | The size and power calibration results are included, together with the limitations of HAC(1) | 5 |
| 7 | HAC(1) remains the primary inference method, with the agreed sensitivities | 6.1 |
| 8 | Failure to reject does not imply a zero economic change; confidence intervals are always reported | 6.3 |
| 9 | The information known before the protocol was frozen is recorded | 8 |
| 10 | Execution gate uses `SEMICON_S20_APPROVED = "yes"`; it does not verify an MD5 hash | 9 |
| 11 | Estimation uses OLS without autoregressive terms; temporal dependence is handled only through Newey–West HAC(1) standard errors | 6.1 |
| 12 | Calibration and diagnostics were closed before `estimation`; no further simulations or specifications would be added | 6.1, 9 |
| 13 | The most negative residual (2018Q4) is recorded only as a descriptive observation; it does not change the primary event date (2018Q3) | 5.5 |
| 14 | 2018Q3 is justified by the effective date of the first Section 301 tariff tranche (6 July 2018, 83 FR 28710); the design is retrospective | 3, 8 |
| 15 | The decomposition uses first differences of log sales for China and AP Other; it is interpretative only and involves no confirmatory tests | 4 |
| 16 | Residual diagnostics cannot rule out large autocorrelations with certainty or identify the data-generating process; they support retaining the specification | 5.5 |
| 17 | The extreme Monte Carlo case is described as the boundary case of a non-invertible MA(1) process | 5.4 |
| 18 | M1's window is justified by the 2018–2019 tariff escalation as a stylised representation | 4 |
| 19 | “China” includes Hong Kong and Macao, as defined in the approved economic framework | 2.2 |
| 20 | Illustrative scenarios use a seasonal model estimated only on pre-event observations; this is distinguished from the M0-implied reference path | 4 |

---

## 1. Purpose and scope

Assess whether, from 2018Q3 onward, the growth of semiconductor sales shipped to China changed relative to sales shipped to the rest of Asia Pacific, and quantify the size of that change together with its uncertainty.

Outside the scope:

- identifying causal effects of trade or industrial policies;
- explaining the market's product composition;
- estimating any model beyond those listed in Section 4.

## 2. Data and definitions

### 2.1 Sources

- Harmonised quarterly project series (`data/processed/quarterly_series_2010_2025.csv`).
- Primary outcome: SIA series (`SIA_vintage12m`) for China and Asia Pacific Other.
- Worldwide and regional context: WSTS series.
- Values are in current (nominal) USD billions.

### 2.2 WSTS regional definition

A WSTS region is **the destination to which the manufacturer ships the semiconductor**, whether to an end customer, distributor or consignee. It is not the billing address, the production location or necessarily the location where the device is ultimately used.

Interpretive consequences:

- **“China” includes mainland China, Hong Kong and Macao**, in line with the project's approved economic framework. It measures chips shipped to recipients in that territory, including supply chains that subsequently re-export finished products.
- “AP Other” is the remainder of the WSTS Asia Pacific region, excluding China as defined above; it is not a homogeneous region.
- Sales attributed to a region are not equivalent to industrial production located there.
- “Americas” is a WSTS sales region, not the United States alone.

Sources: WSTS *Product Classification 2021* (regional definitions) and the SIA market-data page; see Section 12.

### 2.3 Data vintage

- 2015–2024 uses the 12-month revised data vintage, identified as `plus_12_months`.
- 2025 uses the first release, identified as `first_release`, with a different revision horizon from the rest of the series.
- The primary sample ends in 2024Q4. 2025 is included only in the sample-extension sensitivity analysis.
- The first 2025 change (2025Q1) crosses the boundary between vintages and is therefore interpreted cautiously.

### 2.4 Data reconciliation

The sum of China and Asia Pacific Other matches the WSTS Asia Pacific total within ±USD 0.05 billion in 2015–2022 and 2024. Exceptions are:

| Year | China + AP Other | WSTS Asia Pacific | Difference |
|---|---:|---:|---:|
| 2023 | 290.43 | 289.99 | +0.44 |
| 2025 | 437.73 | 439.75 | −2.02 (−0.46%) |

The cause of these differences has not been identified. One unverified possibility is that the sources use different revision horizons. The series' 2025 worldwide total (795.64) matches the value published by WSTS (approximately 795.6).

## 3. Outcome and primary sample

- `y = log(China / AP Other)`. This is equivalent to the logit of China's share within China + AP Other.
- `dy` is the first quarterly difference of `y`.
- Primary sample: 39 quarterly changes, 2015Q2–2024Q4, with **13 pre-event quarters** (through 2018Q2) and **26 post-event quarters** (from 2018Q3 onward).
- `D = 1` from 2018Q3 onward.
- Seasonality: three quarterly indicator variables in every model.

**Why 2018Q3.** This is the quarter in which the first Section 301 tariff tranche on imports from China took effect, on 6 July 2018 (List 1; USTR notice of 20 June 2018, 83 FR 28710). The date is based on a specific institutional event; it is not estimated from the series.

**Retrospective nature of the design.** The event date, models and M1 window were defined retrospectively, with knowledge of later events and results from earlier project phases (Section 8). Earlier announcements — such as the determination and proposed list in the 6 April 2018 notice (83 FR 14906) — may have generated anticipation effects during the pre-event period. The results are therefore interpreted as historical associations, not as those of an experiment designed before the data were observed.

## 4. Models

| Model | Role | Specification | Interpretation |
|---|---|---|---|
| **M0** | **Primary** | `dy ~ season + D` | Sustained change in the quarterly growth of the ratio. Annualised expression: `100·expm1(4β)` |
| **M1** | Complementary | `dy ~ season + transition` (0.25 in 2018Q3–2019Q2) | Total permanent level shift in the log ratio, distributed across four quarters. Expression: `100·expm1(b)` |
| Decomposition | **Interpretative only** | Separate regressions of the **first differences of log sales** for China (Δlog China) and AP Other (Δlog AP Other), using the M0 specification. Since `dy = Δlog China − Δlog AP Other` and the regressors are identical, subtracting the two regressions' coefficients reproduces M0's coefficients (algebraic check in the script). | Indicates whether the change comes from China or AP Other. No additional confirmatory tests are performed using these regressions. |

**M1 window.** The 2018Q3–2019Q2 period represents the initial stage of the 2018–2019 tariff escalation: the entry into force of Section 301 Lists 1 (6 July 2018) and 2 (23 August 2018), the announcement of List 3 on 21 September 2018 (83 FR 47974), and its modification, published on 9 May 2019 (84 FR 20459). Assigning a weight of 0.25 to each of the four quarters is a **stylised representation**; it does not assume that adjustment was uniform or ended in 2019Q2.

**Script review.** For the project close, the attached copy of Script 20 was inspected and its outputs were compared with the console results shared by the author. Claudio also reported reviewing the code and tables included in commit `5913c09`. These checks are not equivalent to independently reproducing the local execution.

### Sensitivity analyses (for robustness, not as additional significance tests)

- Alternative inference for M0: classical, HC3 and HAC(4).
- M1 with HAC(1), classical, HC3 and HAC(4).
- First fully exposed quarter: 2018Q4.
- Indicator for 2020Q1 and 2020Q2, associated with the COVID-19 pandemic. This is a sensitivity analysis, not a control: 2020 also includes inventory accumulation associated with restrictions on Huawei.
- Extension through 2025 using first-release data.

### Exploratory analyses (no p-value)

- Intervention from 2022Q4, compared with the entire preceding period.
- Profile of 24 candidate dates (2017Q2–2023Q1). For dates after 2018Q3, the “pre-event” window already contains the actual event. This exercise is therefore interpreted as an **exploratory scan for possible break dates**, not as a clean placebo test.
- **Illustrative scenarios.** The continuation path is calculated with a seasonal model **estimated exclusively on the 13 pre-event observations** and extrapolated over the 26 post-event quarters. It extrapolates 13 quarters of pre-event growth across 26 quarters and is presented only as an illustration.
- **M0-implied reference path.** This is obtained from M0 by setting D = 0 and using seasonal coefficients estimated on all 39 observations. It differs from the previous extrapolation and is reported separately to translate β into shares.
- Neither path is a causal counterfactual.

## 5. Size and power calibration (final results)

**Configuration:** seed 20261128, 5,000 replications, two-sided significance level α = 0.05 and 39 observations. Processes considered were ρ₁ = 0 (AR1_0), −0.10 (AR1_negative), +0.30 (AR1_positive) and −0.5 (MA1_diff_noise). Each process was evaluated using σ from the seasonal null model estimated on the full sample (σ_full) and the pre-event subsample (σ_pre). No intervention coefficient was estimated.

### 5.1 Minimum detectable effect (80% power, classical test)

| σ | Value | MDE (β per quarter) | Annual change in the ratio |
|---|---:|---:|---:|
| Full sample | 0.04942 | 0.04858 | −17.66% |
| Pre-event | 0.04253 | 0.04181 | −15.40% |

Accumulated over 26 quarters (β·26 relative to a no-change path without seasonality), the minimum detectable effect corresponds to a decline in the ratio of approximately 72% using full-sample σ and 66% using pre-event σ.

### 5.2 Rejection rate under the null hypothesis (H₀: β = 0)

| σ | Process | ρ₁ | Classical test | HAC(1) | HAC(1) Monte Carlo error |
|---|---|---:|---:|---:|---:|
| Full | AR1_0 | 0 | 4.88% | **6.14%** | 0.0034 |
| Full | AR1_negative | −0.1 | 3.20% | 5.10% | 0.0031 |
| Full | AR1_positive | +0.3 | **13.24%** | **11.92%** | 0.0046 |
| Full | MA1_diff_noise | −0.5 | 0.00% | 0.00% | 0 |
| Pre-event | AR1_0 | 0 | 4.76% | **6.50%** | 0.0035 |
| Pre-event | AR1_negative | −0.1 | 3.78% | 5.52% | 0.0032 |
| Pre-event | AR1_positive | +0.3 | **14.70%** | **12.84%** | 0.0047 |
| Pre-event | MA1_diff_noise | −0.5 | 0.00% | 0.00% | 0 |

### 5.3 Power (full-sample σ, ρ = 0)

| β (per quarter) | Annual change in the ratio | Classical test | HAC(1) | HAC(1) Monte Carlo error |
|---|---:|---:|---:|---:|
| −0.05 | −18.13% | 82.30% | 83.26% | 0.0053 |
| −0.04 | −14.79% | 62.94% | 65.46% | 0.0067 |
| −0.03 | −11.31% | 39.92% | 43.02% | 0.0070 |
| −0.02 | −7.69% | 20.90% | 23.76% | 0.0060 |

The console output displayed only these rows. Other scenarios are available in `output/tables/phase3/intervention20/05_power_and_size.csv`.

### 5.4 Reading the calibration

1. **HAC(1) has a rejection rate above the nominal level when ρ = 0:** 6.1% and 6.5%, more than three Monte Carlo errors above the expected 5%. Its slightly higher power in Table 5.3 partly reflects this size distortion; it is not a genuine advantage.
2. **HAC(1) performs reasonably with ρ = −0.1** (5.1% and 5.5%). In that scenario, the classical test is conservative (3.2% and 3.8%).
3. **With ρ = +0.3, neither method maintains an acceptable test size:** rejection rates range from 12% to 15%.
4. **The MA(1) case with ρ₁ = −0.5 has a 0% rejection rate with both standard-error methods.** This is the **boundary case of a non-invertible MA(1) process**: when the noise is in levels, successive changes tend to cancel when summed, and the resulting variance can be much smaller than the estimated variance. This is the interpretation adopted in the protocol; it was not independently verified. The diagnostics in Section 5.5 do not point to this behaviour, although they cannot rule it out with certainty. No levels model is added.
5. **Limited power.** Only large changes can be detected with 80% power (Section 5.1).

### 5.5 Residual diagnostics for the seasonal null model (`dy ~ season`, without D)

Results already obtained:

- n = 39 (13 pre-event and 26 post-event observations), residual standard deviation = 0.04942008 with 35 df (matches `sigma_full`), R² = 0.348, adjusted R² = 0.2921.
- Coefficients: intercept −0.04224 (SE 0.01647; p = 0.0148); season2 +0.09753 (SE 0.02271; p = 0.000132); season3 +0.05180 (p = 0.0287); season4 +0.04270 (p = 0.0684).
- Residuals: minimum −0.107542; first quartile −0.035116; median −0.000913; third quartile 0.040043; maximum 0.071282.

**Residual autocorrelation.** The autocorrelation function (ACF) at lags 1–12 is: −0.103; −0.091; −0.031; −0.145; +0.172; −0.065; +0.053; +0.050; +0.132; −0.061; +0.119; −0.154. None exceeds the 95% bands (approximately ±0.32 with n = 39), and the partial autocorrelation function (PACF) also has no values outside those bands.

| Diagnostic | Result |
|---|---|
| ACF, lag 1 | −0.103 |
| ACF, lags 2–4 | −0.091; −0.031; −0.145 |
| Ljung–Box, lag 4 | X² = 1.8038; df = 4; p = 0.7718 |
| Ljung–Box, lag 8 | X² = 3.6696; df = 8; p = 0.8856 |
| Quarter with the most negative residual (−0.1075) | 2018Q4 |

The Ljung–Box tests were calculated without adjusting degrees of freedom for the model regressors; their results are therefore approximate.

**Interpretation.**

- **No clear evidence of residual dependence was found:** no autocorrelation exceeds the 95% bands, and the Ljung–Box test does not reject the null of no autocorrelation.
- With ρ₁ ≈ −0.10, the point estimate lies between the ρ = 0 and ρ = −0.1 rows of Table 5.2. There, HAC(1) has an empirical test size of 5.1%–6.5%, and the classical test 3.2%–4.9%.
- **Limited diagnostic power.** With n = 39, the standard error of each autocorrelation is approximately 0.16. An indicative interval for ρ₁ therefore extends about ±0.3 around the point estimate. The diagnostics **cannot rule out substantial autocorrelation with certainty or identify the true error-generating process**.
- **These diagnostics support retaining the agreed specification** (OLS without autoregressive terms and HAC(1) as the primary inference method, Section 6.1); they do not motivate an amendment or a model in levels.
- **Most negative residual.** It occurs in **2018Q4** (−0.1075, about 2.2 standard deviations), the first fully exposed quarter and the second quarter with `D = 1`. It is recorded **only as a descriptive observation**: it does not change the primary date, 2018Q3, or justify adding specifications.

## 6. Inference method and interpretation rules

### 6.1 Primary inference

- Estimation uses **OLS without autoregressive terms**. Possible temporal dependence is handled only through standard errors.
- For M0, the primary standard errors are **Newey–West HAC(1)** (Bartlett weights, no prewhitening and finite-sample adjustment n/(n−k)); inference uses a t distribution with n−k degrees of freedom and a two-sided 5% test.
- The HAC(1) p-value is considered **nominal**, given the size distortions documented in Section 5: the rejection rate slightly exceeds the nominal level when ρ ≈ 0 and exceeds it by more when ρ is positive. The diagnostics do not suggest the latter case, but cannot rule it out with certainty.
- Agreed sensitivities: classical, HC3 and HAC(4) standard errors for M0; the same plus HAC(1) for M1; and the other analyses listed in Section 4.
- **Scope fixed before estimation.** Before running `estimation`, the design was closed: no further simulations or specifications would be added. Any change before execution would have had to be recorded as a **dated amendment** in Section 10. After estimation, the primary method was retained and the agreed alternative specifications were reported.

### 6.2 Required reporting

For each model, report the estimate, standard error and 95% confidence interval both on the coefficient scale and on the annualised economic scale (M0) or total-shift scale (M1). The sensitivity analyses described in Section 4 must also be presented.

### 6.3 Reading the results

- **Failure to reject does not mean that the economic change is zero.** Given the minimum detectable effect in Section 5.1, the test may fail to reject even when a moderate effect exists. Interpretation must therefore consider the confidence interval.
- Rejecting the null would not, by itself, demonstrate a causal relationship; the p-value is also nominal.
- Descriptive order of magnitude (not the M0 estimate and not model evidence): annual data show that the China/AP Other ratio grew by about 9.8% per year from 2015 to 2018 and fell by about 0.8% per year from 2018 to 2024. The difference corresponds to β ≈ −0.025 per quarter, about half the MDE, with reference power ranging from approximately 21% (β = −0.02) to 40% (β = −0.03). This is recorded so that a non-significant result is not read as surprising or as proof that no change occurred.
- The conclusion must be based on the estimate and its confidence interval, not solely on whether the p-value is above or below a threshold.

## 7. Prior descriptive context (not model results)

### 7.1 Annual data: China and AP Other (USD billions)

| Year | China | AP Other | China's share |
|---|---:|---:|---:|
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

\* First release.

### 7.2 Three descriptive periods

These are readings of the data, **not statistically demonstrated breaks**:

1. **2015–2018, relative expansion.** The share rises by 7.00 pp (49.02% → 56.02%). Cumulative growth: China +60.74%, AP Other +21.36% (compound annual growth rates of approximately 17.1% and 6.7%).
2. **2018–2021, stabilisation.** The share moves from 56.02% to 56.12% (+0.10 pp). With compound annual growth rates of approximately 6.7% (China) and 6.6% (AP Other), growth is virtually identical.
3. **From 2022, relative weakening.** The annual maximum is in 2021; the share falls to 54.54% in 2022 and 54.85% in 2024 (−1.26 pp relative to 2021).

For 2018–2024, China grows by +16.81% (approximately 2.6% annually) and AP Other by +22.45% (approximately 3.4% annually). The slight reversal depends on the end year because the difference arises mainly in 2022–2024. China continues to grow cumulatively after 2018, although sales decline in 2019, 2022 and 2023.

### 7.3 2025

- Both markets expand: China +17.71% and AP Other +44.31%. China's share falls to 49.78% (−5.08 pp) because AP Other grows faster, **not** because sales shipped to China decline.
- 2025 is a first release and has a different revision horizon from 2015–2024 (Section 2.3). It is not included in the primary sample.
- **AP Other growth is not attributed to memory, artificial intelligence or any other factor.** That remains an open hypothesis requiring product-category data not used in this phase.

### 7.4 Worldwide context (descriptive)

- WSTS worldwide sales: 468.78 (2018) → 795.64 (2025), +69.7% nominal, with pronounced cycles (2019: −12.05%; 2023: −8.22%).
- Americas share: 21.85% (2021) → 30.94% (2024); Asia Pacific: 61.70% → 53.51%.
- Under the definition in Section 2.2, these figures describe shipment destinations; they must not be read as production locations or as effects of industrial policies.

## 8. Disclosure record for the working version: what was known before estimation

1. Results from the structural-break analyses in earlier phases were known.
2. Descriptive Tables 01–03 (worldwide and regional context, China context and the quarterly series) were known. They are generated during calibration, and Table 03 contains the quarterly outcome series; therefore, **calibration was not blind to the data**.
3. σ was calibrated using residuals from the seasonal null model (without D) estimated on the observed sample.
4. **M0 had already been selected as the primary model before the final descriptive tables.** Those tables subsequently strengthened its economic plausibility. This is not evidence in favour of M0 and does not change its role.
5. The three-period descriptive reading (Section 7.2) was formulated after viewing the annual series.
6. Before the estimation stage was enabled, no intervention model had been fitted to the observed series. The seasonal null model (without D) had been estimated to calibrate σ.
7. Before the estimation stage was enabled, the null-model residual diagnostics (ACF, Ljung–Box and the most negative residual in 2018Q4; Section 5.5) were known. They did not change the inference method, models or primary event date.
8. The design is **retrospective** (Section 3): the event date, models and M1 window were defined with knowledge of later events and results from earlier phases.

## 9. Execution gate

The `estimation` stage runs only if:

- this protocol (`docs/EN/phase3c_protocol.md`) and the calibration results exist;
- the explicit approval variable is set:

```r
Sys.setenv(SEMICON_S20_STAGE    = "estimation")
Sys.setenv(SEMICON_S20_APPROVED = "yes")
```

The gate checks for the protocol file and `05_power_and_size.csv`, as well as the approval-variable value. It does not verify the protocol's content, version, signature or date.

The intended sequence was: (1) record protocol approval; (2) set the two variables above; and (3) run `source("R/20_policy_intervention_models.R", encoding = "UTF-8")`.

**Provenance record added at project close (2026-12-10).** According to local file timestamps reported by Claudio, calibration ran on 9 December at 23:25 and estimation on 10 December at 02:08 (Montevideo time). These timestamps are indications, not formal approval records. The author's shared console output confirms that estimation completed successfully. The inspected code copy contains the gate described above. The protocol was not in `docs/` when the consolidation commit was prepared and was added to Git after estimation. Therefore, it is not possible to establish the exact document version available during execution or when it was formally approved. This note records that limitation: it does not reconstruct retroactive approval or change the models or inference rules.

## 10. Amendments

The working version did not record methodological amendments. During the 10 December 2026 close, clarifications on provenance and verification were added to Sections 0–9 and 13. The models, sample and inference method were not changed. No approval record dated before execution was reconstructed.

## 11. General limitations

- Retrospective design and possible anticipation effects within the pre-event period (Section 3).
- Small sample: 13 pre-event and 26 post-event quarters.
- Limited power and test size that depends on autocorrelation (Section 5).
- AP Other may be affected by the same trade escalation (for example, diversion of assembly); the ratio does not distinguish a decline in China from an increase in the rest of the region. The decomposition helps but does not resolve this contamination.
- Nominal series, with no controls for prices, product cycles or demand.
- Sales by shipment destination, not by production or final consumption.
- All results are historical associations.

## 12. Sources

- WSTS, *Product Classification 2021*: https://www.semiconductors.org/wp-content/uploads/2021/02/Product_Classification_2021.pdf (regional definition as shipment destination to an end customer, distributor or consignee).
- SIA, *Semiconductor Market Data*: https://www.semiconductors.org/data-resources/market-data/ (sales by destination region).
- USTR, 20 June 2018 notice (83 FR 28710), initial Section 301 action: https://www.govinfo.gov/content/pkg/FR-2018-06-20/html/2018-13248.htm
- Federal Register, 6 May 2026, summary of Section 301 actions (Lists 1–3 and modifications, including 84 FR 20459): https://www.federalregister.gov/documents/2026/05/06/2026-08806/initiation-of-second-four-year-review-process-chinas-acts-policies-and-practices-related-to
- Script 20 calibration outputs: `output/tables/phase3/intervention20/` (`04_analytical_mde.csv`, `05_power_and_size.csv`) and descriptive Tables `01_`–`03_`.

## 13. Closing checklist and record

- [x] Size and power calibration completed (Section 5).
- [x] Null-model diagnostics recorded (Section 5.5).
- [x] 2018Q3 date justification completed (Section 3).
- [x] Decomposition role confirmed as interpretative only (Section 4).
- [x] Reference script version and execution-identification limits recorded.
- [x] Operational authorisation documented without inventing a prior signature.
- **Historical limitation:** no dated signature or protocol hash is available from the time of estimation.

Unresolved limitation, not blocking the conclusions: the cause of the 2025 reconciliation difference has not been identified (Section 2.4).
