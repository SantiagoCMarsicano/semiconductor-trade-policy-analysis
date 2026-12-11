# Phase 5 — Integrated findings and final conclusions

**English** | [Español](../ES/phase5_synthesis_ES.md)

**Project:** Semiconductors II  
**Analysis period:** 2010–2025  
**Status:** Final synthesis for the analytical close of the project

> **Scope:** the project documents historical patterns and temporal associations. It does not identify causal effects of individual trade or industrial policies.

## 1. Research question and strategy

The project examines the evolution of the global semiconductor market from 2010 to 2025, with particular attention to the regional distribution of sales and China's relative position within Asia Pacific during the U.S.–China trade and technology rivalry.

The empirical strategy combines data construction and validation; descriptive and time-series analysis; the study of possible structural breaks; the development of an institutional policy chronology; and the estimation of intervention models and tests of integration and cointegration.

The central question is the extent to which the trade and technology rivalry coincided over time with changes in semiconductor-sales growth and geographic distribution. The unit of analysis is regional sales classified by **shipment destination** (customer, distributor or consignee), not by billing address, production location or necessarily final-use location. The “China” category includes mainland China, Hong Kong and Macao; “Asia Pacific Other” covers the remainder of Asia Pacific under the classification used.

## 2. Global semiconductor market, 2010–2025

Nominal worldwide sales rose from approximately USD 298.3 billion in 2010 to USD 795.6 billion in 2025. The path was not linear: there was a strong expansion in 2017–2018, a contraction in 2019, a recovery through 2022, another contraction in 2023, and a pronounced expansion in 2024–2025.

Between 2018 and 2025, worldwide sales increased by 69.7% in current U.S. dollars. This change combines volume, price and product-composition effects; it is not equivalent to price-adjusted real growth.

Asia Pacific's share of worldwide sales reached a maximum of approximately **62.5% in 2019**. The subsequent decline did not begin in 2016: it was concentrated between 2021 and 2024, when the share fell from **61.7% to 53.5%**. Over the same period, the **Americas** share rose from 21.9% to 30.9%, a gain of approximately 9.1 percentage points.

These movements describe the destinations to which semiconductors were shipped. They do not demonstrate an equivalent redistribution of production capacity and do not allow changes to be attributed to industrial policies such as the CHIPS and Science Act. A regional series classified by shipment destination cannot directly evaluate policies intended to change production locations.

## 3. China's relative position within Asia Pacific

The comparison between China and Asia Pacific Other reveals three descriptive periods. These should not be confused with formally demonstrated structural breaks.

### 3.1 Relative expansion, 2015–2018

China's share within China + Asia Pacific Other rose from 49.0% in 2015 to 56.0% in 2018. Over this period, compound annual growth rates were approximately 17.1% for China and 6.7% for Asia Pacific Other.

### 3.2 Share stabilisation, 2018–2021

China's share remained virtually stable, moving from 56.0% in 2018 to 56.1% in 2021. Compound annual growth rates were approximately 6.7% for China and 6.6% for Asia Pacific Other.

The stable share does not mean that relative growth estimated by the intervention model remained unchanged. Under specification M0, the model-implied annual growth rate of the China/AP Other ratio shifts from approximately **+10.3% before 2018Q3 to −1.4% from 2018Q3 onward**. The estimated change in relative growth therefore falls in 2018–2019; it should not be described as a change that only became visible after 2021.

### 3.3 Moderate share weakening, 2021–2024

China's annual share within China + Asia Pacific Other peaked at 56.1% in 2021. It stood at 54.9% in 2024, a decline of approximately 1.3 percentage points. Across the full 2018–2024 period, compound annual growth rates were approximately 2.6% for China and 3.4% for Asia Pacific Other; the difference is concentrated mainly in 2022–2024 and depends on the selected end year.

### 3.4 The 2025 observation

In 2025, sales shipped to China rose by approximately 17.7%, while Asia Pacific Other grew by 44.3%. China's share fell to 49.8% because Asia Pacific Other grew faster, not because sales shipped to China contracted.

This figure is a first release (`first_release`), with a different revision horizon from the 12-month revised data vintage (`plus_12_months`) used for 2015–2024. For that reason, 2025 is not part of the primary quarterly sample. Nor is Asia Pacific Other's growth attributed to memory, artificial intelligence or any other specific mechanism: doing so would require product-level data not used in this research.

## 4. Trade and technology rivalry: intervention analysis

Phase 3C assessed whether quarterly growth in the ratio of sales shipped to China relative to Asia Pacific Other changed around 2018Q3, the quarter in which the first Section 301 tariff tranche took effect.

The primary specification, M0, estimated a coefficient of approximately **−0.0280 log points per quarter**. This implies that the annual growth factor of the China/AP Other ratio was **10.6% lower** than under the pre-event regime. The nominal 95% confidence interval was approximately −20.7% to +0.8%, with an HAC(1) p-value of 0.0667.

Therefore, M0 **does not reject the null hypothesis at the 5% level**. The sign and approximate magnitude of the estimate remain similar across several sensitivity analyses, but statistical significance depends on the inference method and some sample decisions. The calibration showed limited power to detect moderate changes.

The growth decomposition suggests that the estimated relative change is explained mainly by slower growth in sales shipped to China, rather than by an acceleration in Asia Pacific Other. However, the component confidence intervals are wide and do not support a conclusive attribution.

The design is retrospective: the institutional date, models and windows were defined with knowledge of later events and results from earlier phases. The coefficient summarises a difference between historical periods that include, in addition to tariff escalation, technology controls, the pandemic, the chip shortage, memory cycles, demand changes and shifts in product composition. It does not identify the causal effect of any particular policy.

## 5. Integration and cointegration

Phase 4 examined whether sales in China and Asia Pacific Other maintain a stable long-run relationship. The primary sample covers 40 quarters, from 2015Q1 through 2024Q4, and uses the SIA data vintage revised at 12 months.

### 5.1 Order of integration

Taken together, ADF tests with seasonal indicator variables and bootstrap p-values, PP and KPSS tests are compatible with I(1) behaviour in both sales series. The levels do not provide strong evidence of stationarity, while the evidence of stationarity is clearer in first differences. Results across tests are not entirely uniform. For example, the KPSS test applied to AP Other in levels does not reject its null hypothesis. The conclusion should therefore be stated as **compatibility with I(1)**, not as a definitive classification.

In the ADF test with seasonal indicators and bootstrap p-values, the level results were 0.180 for China and 0.111 for AP Other; for first differences, they were 0.013 and 0.009, respectively. Complementary PP/KPSS results are reported in `output/tables/phase4/integration22/02_pp_kpss_seasonally_adjusted.csv`.

### 5.2 Fixed vector (1, −1)

The stationarity of the log China/AP Other ratio was examined; this corresponds to the fixed vector (1, −1), or a long-run relationship with unit elasticity. The primary ADF specification, which includes seasonal indicator variables, produced a bootstrap p-value of 0.093. It does not reject the null at 5%, although the result is close to the 10% threshold. Sensitivity specifications including a linear trend and a fixed drift change from 2018Q3 produced p-values of 0.316 and 0.346, respectively. Complementary PP and KPSS tests also do not provide strong joint evidence that the log ratio is stationary.

Consequently, the results do not support a long-run equilibrium relationship with unit elasticity.

### 5.3 Estimated vector: Engle–Granger

The final Engle–Granger test fixed the normalisation in advance: China as the dependent variable and Asia Pacific Other as the explanatory variable. The estimated coefficient was 1.3239, but it is descriptive: without evidence of cointegration, it should not be interpreted as a long-run elasticity.

The residual ADF statistic was −2.0948, compared with a 5% bootstrap critical value of −3.5215. The bootstrap p-value was **0.4265**, with a Monte Carlo standard error of approximately 0.0111. The null hypothesis of no cointegration is not rejected.

The BIC-selected VAR-sieve procedure was VAR(0). China's innovations show indications of autocorrelation (ACF(1) = 0.411; Ljung–Box p-value = 0.021). For Asia Pacific Other, the diagnostic does not reject the null of no autocorrelation at 5% (ACF(1) = 0.299; p-value = 0.270). The bootstrap p-value should be interpreted in light of this specification and the warning from the diagnostic. VAR(1) was not re-estimated: the decision was to document this limitation without opening another specification round.

The first execution of Script 22 stopped during export of the PP and KPSS results because of a row-alignment error: the code attempted to combine objects with 39, 1 and 40 rows. The code was corrected, and subsequent executions completed the block without changing the econometric specification. No separate `session_info_script22.txt` file was retained, so such a record is not reconstructed retrospectively.

Because sufficient evidence of cointegration was not found, neither an error-correction model (ECM) nor a vector error-correction model (VECM) was estimated. Failure to reject the null does not prove that the series have no long-run relationship. With only 40 quarters, the tests have limited ability to detect such a relationship.

## 6. Integrated conclusions

1. The global semiconductor market grew substantially in nominal terms between 2010 and 2025, with pronounced cycles and changes in the regional distribution of shipment destinations.
2. Asia Pacific's share peaked in 2019, and its decline was concentrated between 2021 and 2024. Over the same period, the Americas gained share. These statistics do not directly measure the location of production.
3. China's relative position strengthened between 2015 and 2018. Model M0 estimates a change in relative growth from 2018Q3, but it does not reject the null at 5% and cannot causally attribute the change to a policy. China's share remained close to 56% through 2021 and then declined moderately through 2024.
4. Phase 4 tests find insufficient evidence of cointegration, either with unit elasticity or with an estimated vector. This result does not demonstrate that the markets are economically independent.
5. The project's contribution is to reconstruct and validate regional series, assess their relationships with econometric tools, and provide a transparent interpretation that distinguishes descriptive results, historical associations and causal claims.

## 7. Limitations

- Sales are nominal and reflect shipment destinations, not production or final consumption.
- China includes Hong Kong and Macao; aggregate data cannot separate changes in production, distribution or intermediation.
- Asia Pacific Other is not an untreated control group and may also be affected by the same shocks and supply-chain reorganisation.
- The intervention is assessed using a retrospective design and a small quarterly sample; results are sensitive to the inference method.
- The integration sample contains 40 observations, and the cointegration test has an autocorrelation warning for China's innovations.
- The 2025 observation is a first release and is not directly comparable with the homogeneous data vintage used for 2015–2024. In addition, the reconciliation of China + AP Other against WSTS Asia Pacific retains differences of 0.44 in 2023 and −2.02 in 2025; their cause remains unresolved.
- The design does not identify the causal effects of tariffs, export controls, subsidies or other individual policies.

## 8. Final project status

Analytical Phases 1–4 are complete, and their scripts and outputs are versioned. This Phase 5 document brings together the main findings and records the conclusions and limitations. No further econometric tests remain within the agreed scope. The remaining work is editorial: final consolidation of the bilingual documentation, bilingual figures and tables, and presentation in the portfolio.

## Data and documentation references

- WSTS, *Product Classification 2021* (regional definitions and shipment destination): https://www.semiconductors.org/wp-content/uploads/2021/02/Product_Classification_2021.pdf
- SIA, *Semiconductor Market Data*: https://www.semiconductors.org/data-resources/market-data/
- USTR, 20 June 2018 action notice, 83 FR 28710: https://www.govinfo.gov/content/pkg/FR-2018-06-20/html/2018-13248.htm
- Phase 3C protocol and results: `docs/EN/phase3c_protocol.md` and `docs/EN/phase3c_results.md`.
- Integration and cointegration tables: `output/tables/phase4/integration22/` and `output/tables/phase4/integration23/`.
