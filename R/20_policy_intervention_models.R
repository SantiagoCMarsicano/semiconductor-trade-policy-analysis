# ============================================================
# SEMICONDUCTORS II | Phase 3C
# 20_policy_intervention_models.R
#
# Run from the repository root. Read each block in order.
# Stage 'calibration' (default): description, power, test size.
# Stage 'estimation': intervention models, only after approval.
# Historical associations, not identified causal effects.
# ============================================================

# 0. CONFIGURATION ---------------------------------------------------------
stage <- Sys.getenv("SEMICON_S20_STAGE", "calibration")
stopifnot(stage %in% c("calibration", "estimation"))
input <- "data/processed/quarterly_series_2010_2025.csv"
output <- "output/tables/phase3/intervention20"
protocol <- "docs/EN/phase3c_protocol.md"
seed <- 20261128
reps <- 5000L
alpha <- 0.05

if (!requireNamespace("sandwich", quietly = TRUE)) {
  stop("Install sandwich: install.packages('sandwich')")
}
stopifnot(file.exists(input))
dir.create(output, recursive = TRUE, showWarnings = FALSE)

# Small helper to keep file-writing instructions in one place.
save_table <- function(x, name) {
  path <- file.path(output, paste0(name, ".csv"))
  write.csv(x, path, row.names = FALSE)
  cat("[SAVE]", path, "\n")
}

# 1. DATA PREPARATION ------------------------------------------------------
datos <- read.csv(input, stringsAsFactors = FALSE)
required <- c("quarter", "series", "source", "vintage",
              "quarterly_sales_usd_billions")
stopifnot(all(required %in% names(datos)))

china <- subset(datos, source == "SIA_vintage12m" & series == "China")
ap_other <- subset(datos, source == "SIA_vintage12m" &
                     series == "Asia Pacific Other")
china <- china[order(china$quarter), ]
ap_other <- ap_other[order(ap_other$quarter), ]

# Expected continuous quarterly sequence (2015Q1 to 2025Q4).
expected <- as.vector(t(outer(2015:2025, 1:4, paste, sep = "Q")))
stopifnot(
  identical(china$quarter, expected),
  identical(ap_other$quarter, expected),
  identical(china$vintage, ap_other$vintage),
  all(is.finite(china$quarterly_sales_usd_billions)),
  all(is.finite(ap_other$quarterly_sales_usd_billions)),
  all(china$quarterly_sales_usd_billions > 0),
  all(ap_other$quarterly_sales_usd_billions > 0),
  all(china$vintage[china$quarter <= "2024Q4"] == "plus_12_months"),
  all(china$vintage[china$quarter >= "2025Q1"] == "first_release")
)

base <- data.frame(quarter = china$quarter, vintage = china$vintage,
                   china = china$quarterly_sales_usd_billions,
                   ap_other = ap_other$quarterly_sales_usd_billions)
base$year <- substr(base$quarter, 1, 4)
base$season <- factor(sub(".*Q", "", base$quarter), levels = as.character(1:4))
base$asia_total <- base$china + base$ap_other
base$share <- base$china / base$asia_total
base$ratio <- base$china / base$ap_other
base$y <- log(base$ratio)
base$growth_china <- c(NA_real_, diff(log(base$china)))
base$growth_ap_other <- c(NA_real_, diff(log(base$ap_other)))
base$dy <- c(NA_real_, diff(base$y))
base$vintage_boundary <- c(FALSE, head(base$vintage, -1) != tail(base$vintage, -1))
stopifnot(isTRUE(all.equal(base$dy, base$growth_china - base$growth_ap_other)))

# Main sample: 40 levels, 39 differences, uniform revision horizon.
primary <- subset(base, quarter <= "2024Q4")
reg <- primary[-1, ]
reg$D <- as.integer(reg$quarter >= "2018Q3")
stopifnot(nrow(primary) == 40, nrow(reg) == 39,
          sum(reg$D == 0) == 13, sum(reg$D == 1) == 26)
cat("[SAMPLE] 39 changes: 13 pre-event / 26 post-event\n")

# 2. ECONOMIC CONTEXT (DESCRIPTIVE ONLY) ------------------------------------
# WSTS sales in current USD billions; destinations, not production sites.
wsts <- subset(datos, source == "WSTS")
regions <- c("America", "Europe", "Japan", "Asia Pacific", "Worldwide")
expected_wsts <- as.vector(t(outer(2010:2025, 1:4, paste, sep = "Q")))
stopifnot(setequal(unique(wsts$series), regions),
          all(is.finite(wsts$quarterly_sales_usd_billions)),
          all(wsts$quarterly_sales_usd_billions > 0))
for (region in regions) {
  quarters <- sort(wsts$quarter[wsts$series == region])
  stopifnot(identical(quarters, expected_wsts))
}
wsts$year <- substr(wsts$quarter, 1, 4)
annual <- aggregate(quarterly_sales_usd_billions ~ year + series,
                    data = wsts, FUN = sum)
names(annual)[3] <- "sales_usd_billions"
annual <- annual[order(annual$series, annual$year), ]
world <- subset(annual, series == "Worldwide")
annual$world_share_pct <- 100 * annual$sales_usd_billions /
  world$sales_usd_billions[match(annual$year, world$year)]
annual$annual_growth_pct <- ave(annual$sales_usd_billions, annual$series,
  FUN = function(x) c(NA_real_, 100 * (x[-1] / head(x, -1) - 1)))

# Annual share = annual China sales / annual total, not mean of shares.
asia <- aggregate(cbind(china, ap_other) ~ year + vintage, data = base, FUN = sum)
asia <- asia[order(asia$year), ]
asia$china_share_pct <- 100 * asia$china / (asia$china + asia$ap_other)

save_table(annual, "01_world_regional_context")
save_table(asia, "02_china_annual_context")
save_table(base, "03_quarterly_china_series")

# 3. POWER AND SIZE (BEFORE OBSERVED INTERVENTION ESTIMATION) ----------------
# A null model contains seasonal effects but no intervention.
# Simulations below use synthetic outcomes, not observed intervention effects.
if (stage == "calibration") {
  sigma_full <- sigma(lm(dy ~ season, data = reg))
  sigma_pre <- sigma(lm(dy ~ season, data = subset(reg, D == 0)))
  sigma_cases <- c(full = sigma_full, pre = sigma_pre)

  # X is the fixed design of M0: intercept, 3 seasonal dummies, D.
  # W maps outcomes to OLS coefficients: b = (X'X)^(-1) X'y.
  X <- model.matrix(~ season + D, data = reg)
  n <- nrow(X)
  k <- ncol(X)
  df_res <- n - k
  W <- solve(crossprod(X), t(X))
  index_D <- match("D", colnames(X))
  w <- W[index_D, ]
  critical <- qt(1 - alpha / 2, df_res)

  # Classical exact power under Gaussian iid errors (noncentral t).
  classical_power <- function(beta, s) {
    ncp <- beta / (s * sqrt(sum(w^2)))
    pt(-critical, df_res, ncp = ncp) +
      pt(critical, df_res, ncp = ncp, lower.tail = FALSE)
  }
  mde <- data.frame(sigma_case = names(sigma_cases), sigma = unname(sigma_cases))
  mde$classical_mde <- vapply(mde$sigma, function(s) {
    uniroot(function(b) classical_power(b, s) - 0.80, c(0, 0.30))$root
  }, numeric(1))
  mde$annual_ratio_change_pct_at_negative_mde <- 100 * expm1(-4 * mde$classical_mde)
  save_table(mde, "04_analytical_mde")

  # Four error processes with the same marginal standard deviation.
  # MA(1): differenced iid level noise, lag-1 correlation = -0.5.
  # It is NOT an AR(1) with coefficient -0.5.
  processes <- data.frame(process = c("AR1_0", "AR1_negative", "AR1_positive", "MA1_diff_noise"),
                          rho1 = c(0, -0.10, 0.30, -0.50))
  beta_grid <- round(seq(-0.06, 0.06, 0.01), 2)
  set.seed(seed)
  power_rows <- list()

  for (label in names(sigma_cases)) {
    s <- sigma_cases[[label]]
    for (j in seq_len(nrow(processes))) {
      process <- processes$process[j]
      rho <- processes$rho1[j]
      cat("[SIM]", label, process, "\n")

      # Each column contains one simulated time series of length n.
      if (process == "MA1_diff_noise") {
        Z <- matrix(rnorm((n + 1) * reps), nrow = n + 1)
        E <- s / sqrt(2) * (Z[-1, , drop = FALSE] - Z[-(n + 1), , drop = FALSE])
      } else {
        Z <- matrix(rnorm(n * reps), nrow = n)
        E <- s * Z
        for (i in 2:n) {
          E[i, ] <- rho * E[i - 1, ] + s * sqrt(1 - rho^2) * Z[i, ]
        }
      }

      # OLS errors and residuals for all simulated samples at once.
      # Adding X*b changes the estimated coefficient but not the residuals.
      B <- W %*% E
      U <- E - X %*% B
      se_classical <- sqrt(colSums(U^2) / df_res * sum(w^2))

      # Newey-West lag 1: Bartlett weight = 1/2.
      # The two symmetric cross-products sum to one cross-product.
      V <- sweep(U, 1, w, "*")
      hac_var <- (n / df_res) * (colSums(V^2) +
        colSums(V[-1, , drop = FALSE] * V[-n, , drop = FALSE]))
      stopifnot(all(hac_var > 0), all(se_classical > 0))
      se_hac <- sqrt(hac_var)

      # Verify the algebra against sandwich on a SYNTHETIC response.
      check_data <- reg
      check_data$simulated_y <- E[, 1]
      check_model <- lm(simulated_y ~ season + D, data = check_data)
      check_cov <- sandwich::NeweyWest(check_model, lag = 1,
                                        prewhite = FALSE, adjust = TRUE)
      stopifnot(isTRUE(all.equal(unname(check_cov["D", "D"]),
                                 unname(hac_var[1]), tolerance = 1e-8)))

      # Same simulated disturbances reused across beta values.
      # beta=0 measures test size; other values measure power.
      for (b in beta_grid) {
        beta_hat <- b + B[index_D, ]
        p_classical <- mean(abs(beta_hat / se_classical) > critical)
        p_hac <- mean(abs(beta_hat / se_hac) > critical)
        power_rows[[length(power_rows) + 1L]] <- data.frame(
          sigma_case = label, sigma = s, process = process, rho1 = rho,
          beta = b, annual_ratio_change_pct = 100 * expm1(4 * b),
          classical_rejection_rate = p_classical, hac1_rejection_rate = p_hac,
          hac1_mcse = sqrt(p_hac * (1 - p_hac) / reps), reps = reps)
      }
    }
  }
  power <- do.call(rbind, power_rows)
  save_table(power, "05_power_and_size")
  writeLines(capture.output(sessionInfo()), file.path(output, "session_info_calibration.txt"))
  print(mde, row.names = FALSE)
  cat("\n--- Test size under H0: beta = 0 ---\n")
  print(subset(power, beta == 0), row.names = FALSE)
  cat("\n--- Selected power scenarios ---\n")
  print(subset(power, sigma_case == "full" & process == "AR1_0" &
                 beta %in% c(-0.02, -0.03, -0.04, -0.05)), row.names = FALSE)
  cat("\n[DONE] Calibration only. No observed intervention coefficient estimated.\n")
  cat("Review size/power and approve the protocol before estimation.\n")
}

# ESTIMATION GATE ----------------------------------------------------------
# To proceed after reviewing calibration and approving the protocol:
# Sys.setenv(SEMICON_S20_STAGE = "estimation", SEMICON_S20_APPROVED = "yes")
# source("R/20_policy_intervention_models.R", encoding = "UTF-8")
# Approval is explicit; file existence alone is not approval.
if (stage == "estimation") {
  stopifnot(identical(Sys.getenv("SEMICON_S20_APPROVED"), "yes"),
            file.exists(protocol), file.exists(file.path(output, "05_power_and_size.csv")))

  # 4. M0 - SUSTAINED CHANGE IN RELATIVE GROWTH ------------------------------
  # H0: beta = 0; H1: beta != 0. Only primary hypothesis.
  m0 <- lm(dy ~ season + D, data = reg)

  # Inference helper. OLS coefficients do not change with the covariance method.
  covariance <- function(model, method) {
    switch(method,
      classical = vcov(model),
      HC3 = sandwich::vcovHC(model, type = "HC3"),
      HAC1 = sandwich::NeweyWest(model, lag = 1, prewhite = FALSE, adjust = TRUE),
      HAC4 = sandwich::NeweyWest(model, lag = 4, prewhite = FALSE, adjust = TRUE))
  }
  result <- function(model, term, label, method = "HAC1", role = "sensitivity",
                     horizon = "annual_growth", report_p = TRUE) {
    b <- unname(coef(model)[term])
    se <- sqrt(covariance(model, method)[term, term])
    df_res <- df.residual(model)
    t_stat <- b / se
    lower <- b - qt(0.975, df_res) * se
    upper <- b + qt(0.975, df_res) * se
    factor <- if (horizon == "annual_growth") 4 else 1
    data.frame(model = label, role = role, inference = method, n = nobs(model),
      df_residual = df_res, estimate = b, standard_error = se, t = t_stat,
      p_value = if (report_p) 2 * pt(-abs(t_stat), df_res) else NA_real_,
      ci_lower = lower, ci_upper = upper, economic_horizon = horizon,
      economic_change_pct = 100 * expm1(factor * b),
      economic_ci_lower_pct = 100 * expm1(factor * lower),
      economic_ci_upper_pct = 100 * expm1(factor * upper))
  }

  main_result <- result(m0, "D", "M0_2018Q3", role = "primary")
  m0_sensitivity <- do.call(rbind, lapply(c("classical", "HC3", "HAC4"), function(method) {
    result(m0, "D", "M0_2018Q3", method = method)
  }))

  # 5. M1 - PERMANENT LEVEL SHIFT SPREAD OVER FOUR QUARTERS ------------------
  # H0: theta = 0. The total log-level displacement is theta, not theta/4.
  # Outside the window the growth rate returns to the common seasonal pattern.
  reg$transition <- ifelse(reg$quarter >= "2018Q3" & reg$quarter <= "2019Q2", 0.25, 0)
  stopifnot(sum(reg$transition) == 1)
  m1 <- lm(dy ~ season + transition, data = reg)
  m1_results <- do.call(rbind, lapply(c("HAC1", "classical", "HC3", "HAC4"), function(method) {
    result(m1, "transition", "M1_permanent_level_shift", method = method,
           role = "secondary", horizon = "total_level_shift")
  }))

  # 6. DECOMPOSITION: CHINA AND AP OTHER -----------------------------------
  # Same regressors and sample: beta_ratio = beta_China - beta_APOther.
  # Complementary estimates, not additional confirmatory hypotheses.
  m_china <- lm(growth_china ~ season + D, data = reg)
  m_other <- lm(growth_ap_other ~ season + D, data = reg)
  stopifnot(isTRUE(all.equal(coef(m0), coef(m_china) - coef(m_other), tolerance = 1e-10)))
  components <- rbind(main_result,
    result(m_china, "D", "China_absolute_sales", role = "complementary", report_p = FALSE),
    result(m_other, "D", "AP_Other_absolute_sales", role = "complementary", report_p = FALSE))
  # For the difference's uncertainty use M0 directly, not the sum of
  # separate variances. The two component outcomes are not independent.
  save_table(components, "06_growth_decomposition")

  # 7. SENSITIVITIES AND DIAGNOSTICS ----------------------------------------
  reg$D_q4 <- as.integer(reg$quarter >= "2018Q4")
  m_q4 <- lm(dy ~ season + D_q4, data = reg)

  # COVID block: sensitivity only; may absorb policy-related changes too.
  reg$covid <- as.integer(reg$quarter %in% c("2020Q1", "2020Q2"))
  m_covid <- lm(dy ~ season + D + covid, data = reg)

  # 2025 uses first releases. 2025Q1 growth crosses the revision boundary.
  extended <- base[-1, ]
  extended$D <- as.integer(extended$quarter >= "2018Q3")
  m_extended <- lm(dy ~ season + D, data = extended)

  # 2022 exploratory comparison with the entire previous period.
  # Not an isolated estimate of the incremental export-control effect.
  reg$D_2022 <- as.integer(reg$quarter >= "2022Q4")
  m_2022 <- lm(dy ~ season + D_2022, data = reg)

  results <- rbind(main_result, m0_sensitivity, m1_results,
    result(m_q4, "D_q4", "M0_2018Q4"),
    result(m_covid, "D", "M0_COVID_block"),
    result(m_extended, "D", "M0_extension_2025_mixed_boundary"),
    result(m_2022, "D_2022", "exploratory_2022Q4", role = "exploratory", report_p = FALSE))
  save_table(results, "07_intervention_results")

  # Date sensitivity profile, NOT independent placebos or a p-value.
  # Some alternative pre-periods contain the real 2018 event.
  dates <- reg$quarter[reg$quarter >= "2017Q2" & reg$quarter <= "2023Q1"]
  stopifnot(length(dates) == 24)
  date_profile <- do.call(rbind, lapply(dates, function(date) {
    temp <- reg
    temp$D_date <- as.integer(temp$quarter >= date)
    stopifnot(sum(temp$D_date == 0) >= 8, sum(temp$D_date == 1) >= 8)
    model <- lm(dy ~ season + D_date, data = temp)
    b <- unname(coef(model)["D_date"])
    se <- sqrt(covariance(model, "HAC1")["D_date", "D_date"])
    data.frame(quarter = date, beta = b, abs_t = abs(b / se), actual_event = date == "2018Q3")
  }))
  date_profile$rank <- rank(-date_profile$abs_t, ties.method = "min")
  save_table(date_profile, "08_date_sensitivity_profile")

  u <- residuals(m0)
  diagnostics <- data.frame(n = nobs(m0), residual_sd = sigma(m0),
    r_squared = summary(m0)$r.squared,
    acf_lag1 = as.numeric(acf(u, lag.max = 1, plot = FALSE)$acf[2]),
    ljung_box_lag8_p = Box.test(u, lag = 8, type = "Ljung-Box")$p.value,
    max_leverage = max(hatvalues(m0)))
  # Ljung-Box here is a descriptive residual check; its reference is approximate.
  save_table(diagnostics, "09_residual_diagnostics")

  # 8. ECONOMIC INTERPRETATION ----------------------------------------------
  # All paths start from the observed 2018Q2 level; no causal counterfactual.
  pre <- subset(reg, D == 0)
  post <- subset(reg, D == 1)
  initial_y <- primary$y[primary$quarter == "2018Q2"]
  observed_y <- primary$y[primary$quarter == "2024Q4"]
  pre_model <- lm(dy ~ season, data = pre)
  pre_path <- initial_y + cumsum(predict(pre_model, newdata = post))
  zero_path <- rep(initial_y, nrow(post))
  post_reference <- post
  post_reference$D <- 0
  m0_reference <- initial_y + cumsum(predict(m0, newdata = post_reference))
  m0_fitted <- initial_y + cumsum(predict(m0, newdata = post))
  observed_path <- post$y

  # Separate pre-only extrapolation from the full-sample M0 reference.
  paths <- data.frame(quarter = post$quarter,
    pre_only_share_pct = 100 * plogis(pre_path),
    zero_growth_share_pct = 100 * plogis(zero_path),
    m0_reference_share_pct = 100 * plogis(m0_reference),
    m0_fitted_share_pct = 100 * plogis(m0_fitted),
    observed_share_pct = 100 * plogis(observed_path))
  save_table(paths, "10_illustrative_share_paths")

  scenarios <- data.frame(scenario = c("pre_only_seasonal_extrapolation", "zero_relative_growth",
                                       "observed"),
    final_share_pct = 100 * plogis(c(tail(pre_path, 1), initial_y, observed_y)))
  scenarios$difference_vs_observed_pp <- scenarios$final_share_pct - 100 * plogis(observed_y)
  save_table(scenarios, "11_economic_scenarios")

  translation <- data.frame(beta = unname(coef(m0)["D"]), quarters = nrow(post),
    cumulative_log_ratio_difference = nrow(post) * unname(coef(m0)["D"]),
    reference_share_pct = tail(paths$m0_reference_share_pct, 1),
    fitted_share_pct = tail(paths$m0_fitted_share_pct, 1))
  translation$implied_difference_pp <- translation$fitted_share_pct - translation$reference_share_pct
  save_table(translation, "12_m0_share_translation")

  # Record all coefficients, not just the intervention term, for inspection.
  capture_model <- function(model, label) {
    data.frame(model = label, term = names(coef(model)), estimate = unname(coef(model)))
  }
  save_table(rbind(capture_model(m0, "M0"), capture_model(m1, "M1"),
                   capture_model(m_china, "China"), capture_model(m_other, "AP_Other")),
             "13_model_coefficients")
  writeLines(capture.output(sessionInfo()), file.path(output, "session_info_estimation.txt"))

  cat("\n--- Primary result ---\n")
  print(main_result, row.names = FALSE)
  cat("\n--- Sensitivities and secondary models ---\n")
  print(results, row.names = FALSE)
  cat("\n--- Growth decomposition ---\n")
  print(components, row.names = FALSE)
  cat("\n--- Residual checks ---\n")
  print(diagnostics, row.names = FALSE)
  cat("\n--- 2018Q3 in the date sensitivity profile ---\n")
  print(subset(date_profile, actual_event), row.names = FALSE)
  cat("\n--- Illustrative scenarios ---\n")
  print(scenarios, row.names = FALSE)
  cat("\n[DONE] Estimation. Historical associations, not causal effects.\n")
  # Reset approval to avoid an accidental second estimation in this session.
  Sys.unsetenv("SEMICON_S20_APPROVED")
  Sys.setenv(SEMICON_S20_STAGE = "calibration")
}
