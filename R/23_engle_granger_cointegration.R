# ============================================================
# SEMICONDUCTORS II
# R/23_engle_granger_cointegration.R
#
# PHASE 4 - FINAL COINTEGRATION TEST
#
# Research question:
# Is there evidence of a long-run relationship between China
# and Asia Pacific Other semiconductor sales with an estimated
# cointegrating coefficient?
#
# Primary sample: 2015Q1-2024Q4 (40 quarters)
# Data: SIA fixed +12-month vintage
#
# Method:
#   1. Engle-Granger first-stage regression with quarterly
#      seasonal dummies.
#   2. Residual ADF statistic, with BIC lag selection.
#   3. Bivariate VAR-sieve residual bootstrap under H0 of
#      no cointegration. Paired innovations preserve
#      contemporaneous dependence between the two series.
#
# Bootstrap inference is conditional on the VAR-sieve null
# specification and its residual diagnostics. No conventional
# univariate ADF critical values are used for the residual test.
#
# This script estimates ONE primary Engle-Granger test.
# It does NOT estimate Johansen, a VECM, or additional models.
# ============================================================


# ------------------------------------------------------------
# 1. CONFIGURATION
# ------------------------------------------------------------

input_file <- file.path(
  "data",
  "processed",
  "quarterly_series_2010_2025.csv"
)

table_dir <- file.path(
  "output",
  "tables",
  "phase4",
  "integration23"
)

figure_dir <- file.path(
  "output",
  "figures",
  "EN", "phase4",
  "integration23"
)

EXPECTED_QUARTERS <- unlist(
  lapply(
    2015:2024,
    function(year) paste0(year, "Q", 1:4)
  ),
  use.names = FALSE
)

ADF_MAX_LAG <- 4L
VAR_MAX_LAG <- 2L
BOOT_REPLICATIONS <- 1999L
BOOT_SEED <- 20261210L
ALPHA_PRIMARY <- 0.05

if (!file.exists(input_file)) {
  stop(
    "Missing input file: ",
    input_file,
    ". Run the preceding data-processing scripts first."
  )
}

dir.create(
  table_dir,
  recursive = TRUE,
  showWarnings = FALSE
)

dir.create(
  figure_dir,
  recursive = TRUE,
  showWarnings = FALSE
)


# ------------------------------------------------------------
# 2. HELPER FUNCTIONS
# ------------------------------------------------------------

require_cols <- function(data, columns, object_name) {

  missing <- setdiff(columns, names(data))

  if (length(missing) > 0L) {
    stop(
      object_name,
      ": missing columns: ",
      paste(missing, collapse = ", ")
    )
  }
}


write_output <- function(data, filename, directory = table_dir) {

  utils::write.csv(
    data,
    file = file.path(directory, filename),
    row.names = FALSE,
    na = ""
  )

  message("[SAVE] ", file.path(directory, filename))
}


get_acf_values <- function(x, max_lag = 4L) {

  values <- as.numeric(
    stats::acf(
      x,
      lag.max = max_lag,
      plot = FALSE
    )$acf
  )

  values[seq.int(2L, max_lag + 1L)]
}


# ------------------------------------------------------------
# 3. LOAD AND VALIDATE QUARTERLY DATA
# ------------------------------------------------------------

message("[LOAD] Reading quarterly semiconductor series")

quarterly <- utils::read.csv(
  input_file,
  check.names = FALSE,
  stringsAsFactors = FALSE
)

required_columns <- c(
  "quarter",
  "quarter_end_date",
  "series",
  "source",
  "vintage",
  "quarterly_sales_usd_billions"
)

require_cols(
  quarterly,
  required_columns,
  "Quarterly dataset"
)

quarterly$quarter <- as.character(quarterly$quarter)

quarterly$quarter_end_date <- as.Date(
  quarterly$quarter_end_date
)

quarterly$quarterly_sales_usd_billions <- as.numeric(
  quarterly$quarterly_sales_usd_billions
)

message(
  "[INFO] Available sources: ",
  paste(unique(quarterly$source), collapse = ", ")
)

primary <- quarterly[
  quarterly$source == "SIA_vintage12m" &
    quarterly$series %in% c(
      "China",
      "Asia Pacific Other"
    ),
  ,
  drop = FALSE
]

if (nrow(primary) == 0L) {
  stop(
    "No observations found for SIA_vintage12m ",
    "and the two required regional series."
  )
}


get_primary_series <- function(series_name) {

  x <- primary[
    primary$series == series_name,
    ,
    drop = FALSE
  ]

  if (anyDuplicated(x$quarter)) {
    stop("Duplicated quarters detected in ", series_name)
  }

  x <- x[
    match(EXPECTED_QUARTERS, x$quarter),
    ,
    drop = FALSE
  ]

  if (
    nrow(x) != length(EXPECTED_QUARTERS) ||
    anyNA(x$quarter)
  ) {
    stop(
      series_name,
      ": expected exactly 40 consecutive quarters."
    )
  }

  if (
    anyNA(x$quarter_end_date) ||
    any(!is.finite(x$quarterly_sales_usd_billions)) ||
    any(x$quarterly_sales_usd_billions <= 0)
  ) {
    stop(
      "Invalid dates or sales values in ",
      series_name
    )
  }

  if (!all(x$vintage == "plus_12_months")) {
    stop(
      "Unexpected vintage in ",
      series_name,
      ". Expected plus_12_months."
    )
  }

  x
}


china <- get_primary_series("China")
ap_other <- get_primary_series("Asia Pacific Other")

if (!identical(china$quarter, ap_other$quarter)) {
  stop("China and AP Other quarters are not aligned.")
}

if (!identical(
  china$quarter_end_date,
  ap_other$quarter_end_date
)) {
  stop("China and AP Other dates are not aligned.")
}

if (!identical(china$vintage, ap_other$vintage)) {
  stop("China and AP Other vintages are not aligned.")
}


# ------------------------------------------------------------
# 4. CONSTRUCT THE ANALYSIS DATASET
# ------------------------------------------------------------

analysis_data <- data.frame(
  quarter = china$quarter,
  quarter_end_date = china$quarter_end_date,
  china_sales = china$quarterly_sales_usd_billions,
  ap_other_sales = ap_other$quarterly_sales_usd_billions,
  log_china = log(china$quarterly_sales_usd_billions),
  log_ap_other = log(ap_other$quarterly_sales_usd_billions),
  stringsAsFactors = FALSE
)

analysis_data$quarter_number <- as.integer(
  sub("^.*Q", "", analysis_data$quarter)
)

analysis_data$season <- factor(
  analysis_data$quarter_number,
  levels = 1:4,
  labels = c("Q1", "Q2", "Q3", "Q4")
)

analysis_data$time_index <- seq_len(nrow(analysis_data))

if (
  nrow(analysis_data) != 40L ||
  anyNA(analysis_data$season)
) {
  stop("The primary analysis sample is not valid.")
}

message("[VALIDATION] Primary sample constructed")
message("Observations: ", nrow(analysis_data))
message("First quarter: ", analysis_data$quarter[1])
message("Last quarter: ", tail(analysis_data$quarter, 1))
message("Vintage: ", unique(china$vintage))


# ------------------------------------------------------------
# 5. FIRST-STAGE ENGLE-GRANGER REGRESSION
# ------------------------------------------------------------
#
# log(China_t) = alpha + beta*log(AP_Other_t)
#                + quarterly seasonal dummies + u_t
#
# The coefficient beta is estimated, not fixed at one.
# Primary normalization is fixed ex ante: China is dependent
# and AP Other is explanatory. The inverse is not estimated.
# Seasonal dummies are included in the cointegrating
# regression. The residual ADF regression therefore has
# no additional intercept or trend.
# ------------------------------------------------------------

message("[EG] Estimating the cointegrating regression")

cointegrating_fit <- stats::lm(
  log_china ~ log_ap_other + season,
  data = analysis_data
)

if (cointegrating_fit$rank < length(coef(cointegrating_fit))) {
  stop("The first-stage cointegrating regression is rank deficient.")
}

cointegrating_residuals <- as.numeric(
  residuals(cointegrating_fit)
)

fitted_china <- as.numeric(
  fitted(cointegrating_fit)
)

beta_hat <- unname(
  coef(cointegrating_fit)["log_ap_other"]
)

if (!is.finite(beta_hat)) {
  stop("The estimated cointegrating coefficient is not finite.")
}

message("[EG] Estimated elasticity: ", round(beta_hat, 6))


# ------------------------------------------------------------
# 6. RESIDUAL ADF DATA CONSTRUCTION
# ------------------------------------------------------------

make_residual_adf_data <- function(
    residual_series,
    max_lag
) {

  n <- length(residual_series)

  if (any(!is.finite(residual_series))) {
    stop("Non-finite values in cointegrating residuals.")
  }

  if (n <= max_lag + 2L) {
    stop("Insufficient observations for residual ADF.")
  }

  delta_residual <- diff(residual_series)

  # Identical effective sample for all candidate lag orders.
  t_index <- seq.int(max_lag + 2L, n)

  dat <- data.frame(
    dy = delta_residual[t_index - 1L],
    u_lag = residual_series[t_index - 1L]
  )

  for (j in seq_len(max_lag)) {
    dat[[paste0("dlag", j)]] <-
      delta_residual[t_index - j - 1L]
  }

  dat
}


# ------------------------------------------------------------
# 7. RESIDUAL ADF WITH BIC LAG SELECTION
# ------------------------------------------------------------

fit_residual_adf <- function(
    residual_series,
    max_lag
) {

  dat <- make_residual_adf_data(
    residual_series = residual_series,
    max_lag = max_lag
  )

  candidates <- lapply(
    0:max_lag,
    function(p) {

      rhs <- "u_lag"

      if (p > 0L) {
        rhs <- c(
          rhs,
          paste0("dlag", seq_len(p))
        )
      }

      # No intercept or trend: deterministic components
      # are included in the first-stage regression.
      formula <- stats::as.formula(
        paste(
          "dy ~ 0 +",
          paste(rhs, collapse = " + ")
        )
      )

      stats::lm(
        formula,
        data = dat
      )
    }
  )

  bic_values <- vapply(
    candidates,
    stats::BIC,
    numeric(1)
  )

  best_index <- which.min(bic_values)
  best_fit <- candidates[[best_index]]
  selected_lag <- best_index - 1L

  coefficient_table <- summary(best_fit)$coefficients

  if (!"u_lag" %in% rownames(coefficient_table)) {
    stop("The residual ADF regression did not estimate u_lag.")
  }

  statistic <- as.numeric(
    coefficient_table["u_lag", "t value"]
  )

  list(
    fit = best_fit,
    lag = selected_lag,
    statistic = statistic,
    bic = bic_values[best_index],
    data = dat,
    all_bic = data.frame(
      lag = 0:max_lag,
      BIC = bic_values
    )
  )
}


observed_adf <- fit_residual_adf(
  residual_series = cointegrating_residuals,
  max_lag = ADF_MAX_LAG
)

message(
  "[EG] Residual ADF statistic: ",
  round(observed_adf$statistic, 6)
)

message(
  "[EG] BIC-selected ADF lag: ",
  observed_adf$lag
)


# ------------------------------------------------------------
# 8. SEASONAL COMPONENTS FOR THE BOOTSTRAP NULL
# ------------------------------------------------------------
#
# Estimate quarterly effects while controlling for a linear
# time trend. This prevents the seasonal coefficients from
# absorbing the fact that later quarters occur at higher
# points of an upward-trending I(1) series.
#
# IMPORTANT:
# Only the centered seasonal component is removed.
# The fitted intercept and linear trend are NOT subtracted.
# The adjusted series therefore retain their stochastic
# trend and drift for the bivariate VAR-sieve bootstrap.
# ------------------------------------------------------------

estimate_seasonal_component <- function(
    y,
    season,
    time_index,
    series_name
) {

  seasonal_fit <- stats::lm(
    y ~ season + time_index
  )

  coefficients <- stats::coef(seasonal_fit)
  season_levels <- levels(season)

  season_terms <- paste0(
    "season",
    season_levels[-1L]
  )

  if (!all(season_terms %in% names(coefficients))) {
    stop(
      "Could not recover all seasonal coefficients for ",
      series_name
    )
  }

  # Treatment-coded seasonal effects relative to Q1.
  # Centering makes the four quarterly effects sum to zero.
  seasonal_effects <- c(
    0,
    as.numeric(coefficients[season_terms])
  )

  names(seasonal_effects) <- season_levels

  centered_effects <- seasonal_effects -
    mean(seasonal_effects)

  seasonal_component <- as.numeric(
    centered_effects[as.character(season)]
  )

  adjusted_series <- as.numeric(y) -
    seasonal_component

  profile <- data.frame(
    series = series_name,
    season = season_levels,
    treatment_effect_vs_Q1 = as.numeric(seasonal_effects),
    centered_seasonal_effect = as.numeric(centered_effects),
    stringsAsFactors = FALSE
  )

  list(
    fit = seasonal_fit,
    component = seasonal_component,
    adjusted = adjusted_series,
    profile = profile
  )
}


seasonal_china <- estimate_seasonal_component(
  y = analysis_data$log_china,
  season = analysis_data$season,
  time_index = analysis_data$time_index,
  series_name = "China"
)

seasonal_ap_other <- estimate_seasonal_component(
  y = analysis_data$log_ap_other,
  season = analysis_data$season,
  time_index = analysis_data$time_index,
  series_name = "AP_Other"
)

seasonal_component_china <- seasonal_china$component
seasonal_component_ap_other <- seasonal_ap_other$component

adjusted_china <- seasonal_china$adjusted
adjusted_ap_other <- seasonal_ap_other$adjusted

seasonal_profile <- rbind(
  seasonal_china$profile,
  seasonal_ap_other$profile
)

write_output(
  seasonal_profile,
  "09_bootstrap_seasonal_profile.csv"
)

# The bootstrap VAR is fitted to paired first differences:
# AP Other first, China second.
delta_data <- cbind(
  d_ap_other = diff(adjusted_ap_other),
  d_china = diff(adjusted_china)
)

if (
  nrow(delta_data) != 39L ||
  any(!is.finite(delta_data))
) {
  stop("Invalid first differences for the bootstrap VAR.")
}


# ------------------------------------------------------------
# 9. BIVARIATE VAR DESIGN
# ------------------------------------------------------------

make_var_design <- function(
    delta_matrix,
    rows,
    p
) {

  x_matrix <- matrix(
    1,
    nrow = length(rows),
    ncol = 1
  )

  colnames(x_matrix) <- "intercept"

  if (p > 0L) {

    for (j in seq_len(p)) {

      lagged <- delta_matrix[
        rows - j,
        ,
        drop = FALSE
      ]

      colnames(lagged) <- paste0(
        "lag",
        j,
        "_",
        colnames(delta_matrix)
      )

      x_matrix <- cbind(
        x_matrix,
        lagged
      )
    }
  }

  y_matrix <- delta_matrix[
    rows,
    ,
    drop = FALSE
  ]

  list(
    x = x_matrix,
    y = y_matrix
  )
}


fit_var_candidate <- function(
    delta_matrix,
    rows,
    p
) {

  design <- make_var_design(
    delta_matrix,
    rows,
    p
  )

  if (qr(design$x)$rank < ncol(design$x)) {
    stop("Rank-deficient VAR design at lag ", p)
  }

  coefficients <- qr.solve(
    design$x,
    design$y
  )

  innovations <- design$y -
    design$x %*% coefficients

  sigma <- crossprod(innovations) /
    nrow(innovations)

  determinant_result <- determinant(
    sigma,
    logarithm = TRUE
  )

  if (
    determinant_result$sign <= 0 ||
    !is.finite(as.numeric(determinant_result$modulus))
  ) {
    stop(
      "The VAR innovation covariance matrix is not positive definite."
    )
  }

  log_determinant <- as.numeric(
    determinant_result$modulus
  )

  # Multivariate Gaussian BIC, omitting the covariance
  # parameter count because it is constant across lag orders.
  n_effective <- nrow(design$y)
  parameter_count <- ncol(design$x) * ncol(design$y)

  bic <- n_effective * log_determinant +
    parameter_count * log(n_effective)

  list(
    coefficients = coefficients,
    innovations = innovations,
    sigma = sigma,
    bic = bic,
    p = p,
    n = n_effective
  )
}


# ------------------------------------------------------------
# 10. SELECT VAR ORDER BY BIC
# ------------------------------------------------------------
#
# Use a common effective sample for all candidate VAR orders.
# Maximum order is fixed at two quarterly lags.
# ------------------------------------------------------------

message("[BOOTSTRAP] Selecting the bivariate VAR order")

n_delta <- nrow(delta_data)

if (n_delta <= VAR_MAX_LAG + 5L) {
  stop("Insufficient observations for bootstrap VAR selection.")
}

common_rows <- seq.int(
  VAR_MAX_LAG + 1L,
  n_delta
)

var_candidates <- lapply(
  0:VAR_MAX_LAG,
  function(p) {
    fit_var_candidate(
      delta_matrix = delta_data,
      rows = common_rows,
      p = p
    )
  }
)

var_bic <- data.frame(
  lag = 0:VAR_MAX_LAG,
  BIC = vapply(
    var_candidates,
    function(x) x$bic,
    numeric(1)
  ),
  effective_observations = vapply(
    var_candidates,
    function(x) x$n,
    integer(1)
  )
)

selected_var_lag <- var_bic$lag[
  which.min(var_bic$BIC)
]

# Refit the selected VAR using all observations available
# for that lag order.
final_var_rows <- seq.int(
  selected_var_lag + 1L,
  n_delta
)

var_fit <- fit_var_candidate(
  delta_matrix = delta_data,
  rows = final_var_rows,
  p = selected_var_lag
)

var_innovations <- var_fit$innovations

var_innovations <- sweep(
  var_innovations,
  2,
  colMeans(var_innovations),
  FUN = "-"
)

innovation_covariance <- stats::cov(
  var_innovations
)

innovation_determinant <- determinant(
  innovation_covariance,
  logarithm = TRUE
)

if (innovation_determinant$sign <= 0) {
  stop(
    "Bootstrap VAR innovations do not have a full-rank ",
    "covariance matrix. The no-cointegration bootstrap ",
    "cannot be used safely."
  )
}

message(
  "[BOOTSTRAP] Selected VAR lag: ",
  selected_var_lag
)


# ------------------------------------------------------------
# 11. VAR INNOVATION DIAGNOSTICS
# ------------------------------------------------------------

var_diagnostic_list <- lapply(
  seq_len(ncol(var_innovations)),
  function(j) {

    e <- as.numeric(var_innovations[, j])

    acf_values <- get_acf_values(
      e,
      max_lag = 4L
    )

    # Diagnostic only: this is a univariate Ljung-Box test
    # applied equation by equation. The fitdf adjustment
    # (approximately the selected VAR lag order) is not a
    # formal multivariate VAR Portmanteau test. With VAR(0),
    # fitdf is zero and no dynamic parameters are adjusted for.
    lb <- stats::Box.test(
      e,
      lag = 4L,
      type = "Ljung-Box",
      fitdf = min(selected_var_lag, 3L)
    )

    data.frame(
      innovation = colnames(var_innovations)[j],
      selected_VAR_lag = selected_var_lag,
      observations = length(e),
      acf_lag1 = acf_values[1],
      acf_lag2 = acf_values[2],
      acf_lag3 = acf_values[3],
      acf_lag4 = acf_values[4],
      ljung_box_lag4_p = lb$p.value,
      serial_correlation_warning =
        is.finite(lb$p.value) && lb$p.value < 0.05,
      stringsAsFactors = FALSE
    )
  }
)

var_innovation_diagnostics <- do.call(
  rbind,
  var_diagnostic_list
)

innovation_correlation <- stats::cor(
  var_innovations[, 1],
  var_innovations[, 2]
)

var_warning <- any(
  var_innovation_diagnostics$serial_correlation_warning
)

write_output(
  var_bic,
  "03_var_order_selection.csv"
)

write_output(
  var_innovation_diagnostics,
  "04_var_innovation_diagnostics.csv"
)

message(
  "[INFO] Correlation between paired VAR innovations: ",
  round(innovation_correlation, 4)
)

print(var_bic)
print(var_innovation_diagnostics)


# ------------------------------------------------------------
# 12. SIMULATE PAIRED FIRST DIFFERENCES UNDER H0
# ------------------------------------------------------------
#
# H0: no cointegration.
#
# The two adjusted log-level series are generated as separate
# stochastic trends driven by a bivariate VAR in first
# differences. Paired residual resampling preserves
# contemporaneous dependence between innovations.
#
# The bootstrap conditions on:
#   - the initial adjusted levels;
#   - the centered quarterly seasonal profiles estimated
#     while controlling for a linear time trend;
#   - the selected VAR-sieve specification.
#
# A full-rank innovation covariance is required so that the
# bootstrap null does not impose a single common stochastic
# trend by construction.
# ------------------------------------------------------------

simulate_null_differences <- function(
    observed_differences,
    fitted_var
) {

  n <- nrow(observed_differences)
  p <- fitted_var$p

  simulated <- matrix(
    NA_real_,
    nrow = n,
    ncol = ncol(observed_differences)
  )

  colnames(simulated) <- colnames(observed_differences)

  if (p > 0L) {
    simulated[seq_len(p), ] <-
      observed_differences[seq_len(p), , drop = FALSE]
  }

  innovation_pool <- fitted_var$innovations

  for (t in seq.int(p + 1L, n)) {

    x_row <- 1

    if (p > 0L) {

      lagged_rows <- simulated[
        seq.int(t - 1L, t - p),
        ,
        drop = FALSE
      ]

      x_row <- c(
        x_row,
        as.vector(t(lagged_rows))
      )
    }

    conditional_mean <- as.numeric(
      x_row %*% fitted_var$coefficients
    )

    innovation_index <- sample.int(
      nrow(innovation_pool),
      size = 1L
    )

    simulated[t, ] <- conditional_mean +
      innovation_pool[innovation_index, ]
  }

  simulated
}


# ------------------------------------------------------------
# 13. REBUILD NULL LEVEL SERIES
# ------------------------------------------------------------

simulate_null_levels <- function() {

  simulated_differences <- simulate_null_differences(
    observed_differences = delta_data,
    fitted_var = var_fit
  )

  simulated_adjusted_ap_other <- c(
    adjusted_ap_other[1],
    adjusted_ap_other[1] +
      cumsum(simulated_differences[, "d_ap_other"])
  )

  simulated_adjusted_china <- c(
    adjusted_china[1],
    adjusted_china[1] +
      cumsum(simulated_differences[, "d_china"])
  )

  simulated_ap_other <- simulated_adjusted_ap_other +
    seasonal_component_ap_other

  simulated_china <- simulated_adjusted_china +
    seasonal_component_china

  list(
    log_ap_other = as.numeric(simulated_ap_other),
    log_china = as.numeric(simulated_china)
  )
}


# ------------------------------------------------------------
# 14. BOOTSTRAP ENGLE-GRANGER STATISTIC
# ------------------------------------------------------------

bootstrap_engle_granger_statistic <- function(
    simulated_china,
    simulated_ap_other,
    season,
    max_adf_lag
) {

  simulated_data <- data.frame(
    log_china = simulated_china,
    log_ap_other = simulated_ap_other,
    season = season
  )

  simulated_cointegration_fit <- stats::lm(
    log_china ~ log_ap_other + season,
    data = simulated_data
  )

  simulated_residuals <- as.numeric(
    residuals(simulated_cointegration_fit)
  )

  simulated_adf <- fit_residual_adf(
    residual_series = simulated_residuals,
    max_lag = max_adf_lag
  )

  simulated_adf$statistic
}


# ------------------------------------------------------------
# 15. RUN THE SINGLE PRIMARY BOOTSTRAP TEST
# ------------------------------------------------------------

message("")
message("==============================================")
message("ENGLE-GRANGER BOOTSTRAP")
message("==============================================")
message("Replications: ", BOOT_REPLICATIONS)
message("ADF maximum lag: ", ADF_MAX_LAG)
message("VAR maximum lag: ", VAR_MAX_LAG)
message("Seed: ", BOOT_SEED)

set.seed(BOOT_SEED)

bootstrap_statistics <- rep(
  NA_real_,
  BOOT_REPLICATIONS
)

for (b in seq_len(BOOT_REPLICATIONS)) {

  null_levels <- simulate_null_levels()

  bootstrap_statistics[b] <-
    bootstrap_engle_granger_statistic(
      simulated_china = null_levels$log_china,
      simulated_ap_other = null_levels$log_ap_other,
      season = analysis_data$season,
      max_adf_lag = ADF_MAX_LAG
    )

  if (b %% 250L == 0L) {
    message(
      "[BOOTSTRAP] Completed ",
      b,
      " / ",
      BOOT_REPLICATIONS
    )
  }
}

valid_bootstrap_statistics <- bootstrap_statistics[
  is.finite(bootstrap_statistics)
]

if (length(valid_bootstrap_statistics) < 0.99 * BOOT_REPLICATIONS) {
  stop(
    "More than 1% of bootstrap replications failed. ",
    "Do not interpret the test."
  )
}

if (length(valid_bootstrap_statistics) != BOOT_REPLICATIONS) {
  warning(
    "Some bootstrap replications were non-finite. ",
    "The empirical p-value uses only valid replications."
  )
}

bootstrap_p_value <- (
  1 + sum(
    valid_bootstrap_statistics <= observed_adf$statistic
  )
) / (
  length(valid_bootstrap_statistics) + 1
)

bootstrap_mcse <- sqrt(
  bootstrap_p_value *
    (1 - bootstrap_p_value) /
    (length(valid_bootstrap_statistics) + 1)
)

bootstrap_critical_values <- stats::quantile(
  valid_bootstrap_statistics,
  probs = c(0.01, 0.05, 0.10),
  names = FALSE,
  type = 1
)

names(bootstrap_critical_values) <- c(
  "critical_1pct",
  "critical_5pct",
  "critical_10pct"
)


# ------------------------------------------------------------
# 16. RESIDUAL ADF DIAGNOSTICS
# ------------------------------------------------------------

adf_equation_residuals <- as.numeric(
  residuals(observed_adf$fit)
)

adf_acf <- get_acf_values(
  adf_equation_residuals,
  max_lag = 4L
)

adf_lb <- stats::Box.test(
  adf_equation_residuals,
  lag = 8L,
  type = "Ljung-Box",
  fitdf = min(observed_adf$lag, 7L)
)

adf_residual_warning <- is.finite(adf_lb$p.value) &&
  adf_lb$p.value < 0.05

adf_residual_diagnostics <- data.frame(
  observations = length(adf_equation_residuals),
  selected_ADF_lag = observed_adf$lag,
  residual_sd = stats::sd(adf_equation_residuals),
  acf_lag1 = adf_acf[1],
  acf_lag2 = adf_acf[2],
  acf_lag3 = adf_acf[3],
  acf_lag4 = adf_acf[4],
  ljung_box_lag8_statistic = as.numeric(adf_lb$statistic),
  ljung_box_lag8_df = as.numeric(adf_lb$parameter),
  ljung_box_lag8_p = adf_lb$p.value,
  residual_serial_correlation_warning = adf_residual_warning,
  stringsAsFactors = FALSE
)

write_output(
  adf_residual_diagnostics,
  "05_adf_residual_diagnostics.csv"
)


# ------------------------------------------------------------
# 17. DECISION RULE
# ------------------------------------------------------------

if (bootstrap_p_value < ALPHA_PRIMARY) {

  if (var_warning) {

    decision <- paste(
      "Numerical rejection at 5%, but VAR innovation",
      "diagnostics flag serial correlation. Treat the",
      "bootstrap inference as inconclusive."
    )

  } else {

    decision <- paste(
      "Reject the null of no cointegration at 5%.",
      "Evidence supports a cointegrating relationship",
      "under the specified seasonal model and bootstrap."
    )
  }

} else if (bootstrap_p_value < 0.10) {

  decision <- paste(
    "No rejection at 5%. The result is marginal at 10%;",
    "do not treat it as clear evidence of cointegration."
  )

} else {

  decision <- paste(
    "No evidence sufficient to reject the null of no",
    "cointegration. This is not proof that cointegration",
    "is absent."
  )
}

if (adf_residual_warning) {

  decision <- paste(
    decision,
    "The residual ADF equation also shows remaining",
    "serial-correlation warning."
  )
}

bootstrap_assumptions_status <- if (var_warning) {
  "VAR residual serial-correlation warning"
} else {
  "No Ljung-Box rejection at 5% in VAR innovations"
}


# ------------------------------------------------------------
# 18. EXPORT PRIMARY RESULT
# ------------------------------------------------------------

summary_result <- data.frame(
  test = "Engle-Granger residual-based test",
  sample_start = analysis_data$quarter[1],
  sample_end = tail(analysis_data$quarter, 1),
  observations = nrow(analysis_data),
  source = "SIA_vintage12m",
  vintage = "plus_12_months",
  normalization = paste(
    "China is dependent; AP Other is explanatory;",
    "inverse regression is not estimated"
  ),
  first_stage = "log_china ~ log_ap_other + seasonal dummies",
  estimated_cointegrating_coefficient = beta_hat,
  residual_ADF_statistic = observed_adf$statistic,
  selected_ADF_lag = observed_adf$lag,
  residual_ADF_BIC = observed_adf$bic,
  selected_VAR_lag = selected_var_lag,
  paired_innovation_correlation = innovation_correlation,
  bootstrap_replications = length(valid_bootstrap_statistics),
  bootstrap_p_value = bootstrap_p_value,
  bootstrap_MCSE = bootstrap_mcse,
  bootstrap_critical_1pct = bootstrap_critical_values[1],
  bootstrap_critical_5pct = bootstrap_critical_values[2],
  bootstrap_critical_10pct = bootstrap_critical_values[3],
  reject_no_cointegration_5pct =
    bootstrap_p_value < ALPHA_PRIMARY,
  reject_no_cointegration_10pct =
    bootstrap_p_value < 0.10,
  VAR_innovation_diagnostics = bootstrap_assumptions_status,
  VAR_innovation_warning = var_warning,
  residual_ADF_serial_correlation_warning =
    adf_residual_warning,
  decision = decision,
  stringsAsFactors = FALSE
)

write_output(
  summary_result,
  "01_engle_granger_summary.csv"
)


# ------------------------------------------------------------
# 19. EXPORT FIRST-STAGE COEFFICIENTS
# ------------------------------------------------------------

coefficient_table <- as.data.frame(
  summary(cointegrating_fit)$coefficients
)

coefficient_table$term <- rownames(coefficient_table)
rownames(coefficient_table) <- NULL

names(coefficient_table) <- c(
  "estimate",
  "standard_error",
  "t_value",
  "ols_p_value_descriptive_only",
  "term"
)

coefficient_table <- coefficient_table[
  ,
  c(
    "term",
    "estimate",
    "standard_error",
    "t_value",
    "ols_p_value_descriptive_only"
  )
]

write_output(
  coefficient_table,
  "02_cointegrating_regression.csv"
)


# ------------------------------------------------------------
# 20. EXPORT BOOTSTRAP DISTRIBUTION AND RESIDUALS
# ------------------------------------------------------------

bootstrap_distribution <- data.frame(
  replication = seq_along(bootstrap_statistics),
  residual_ADF_statistic = bootstrap_statistics
)

write_output(
  bootstrap_distribution,
  "06_bootstrap_distribution.csv"
)

cointegrating_residual_table <- data.frame(
  quarter = analysis_data$quarter,
  quarter_end_date = analysis_data$quarter_end_date,
  cointegrating_residual = cointegrating_residuals,
  stringsAsFactors = FALSE
)

write_output(
  cointegrating_residual_table,
  "07_cointegrating_residuals.csv"
)

write_output(
  observed_adf$all_bic,
  "08_residual_ADF_lag_selection.csv"
)


# ------------------------------------------------------------
# 21. FIGURE: COINTEGRATING REGRESSION AND RESIDUAL DIAGNOSTICS
# ------------------------------------------------------------

figure_file <- file.path(
  figure_dir,
  "fig01_engle_granger_diagnostics.png"
)

grDevices::png(
  filename = figure_file,
  width = 2000,
  height = 1500,
  res = 220
)

old_par <- graphics::par(
  mfrow = c(2, 2),
  mar = c(4, 4, 3, 1)
)

quarter_ticks <- seq(
  1,
  nrow(analysis_data),
  by = 4
)

graphics::plot(
  analysis_data$time_index,
  analysis_data$log_china,
  type = "l",
  lwd = 2,
  xaxt = "n",
  xlab = "Quarter",
  ylab = "Log sales",
  main = "China: observed and fitted"
)

graphics::lines(
  analysis_data$time_index,
  fitted_china,
  lty = 2,
  lwd = 2
)

graphics::axis(
  1,
  at = quarter_ticks,
  labels = analysis_data$quarter[quarter_ticks],
  las = 2,
  cex.axis = 0.7
)

graphics::legend(
  "topleft",
  legend = c("Observed China", "Engle-Granger fitted"),
  lty = c(1, 2),
  lwd = 2,
  bty = "n",
  cex = 0.8
)

graphics::plot(
  analysis_data$time_index,
  cointegrating_residuals,
  type = "l",
  lwd = 2,
  xaxt = "n",
  xlab = "Quarter",
  ylab = "Residual",
  main = "Cointegrating residuals"
)

graphics::abline(
  h = 0,
  lty = 2
)

graphics::axis(
  1,
  at = quarter_ticks,
  labels = analysis_data$quarter[quarter_ticks],
  las = 2,
  cex.axis = 0.7
)

stats::acf(
  cointegrating_residuals,
  lag.max = 8,
  main = "ACF: cointegrating residuals"
)

graphics::plot(
  delta_data[, "d_ap_other"],
  delta_data[, "d_china"],
  pch = 19,
  xlab = "AP Other adjusted log change",
  ylab = "China adjusted log change",
  main = "Paired quarterly innovations input"
)

graphics::abline(
  stats::lm(
    delta_data[, "d_china"] ~ delta_data[, "d_ap_other"]
  ),
  lty = 2
)

graphics::par(old_par)
grDevices::dev.off()

message("[FIGURE] ", figure_file)


# ------------------------------------------------------------
# 22. SESSION INFORMATION
# ------------------------------------------------------------

session_file <- file.path(
  table_dir,
  "session_info_script23.txt"
)

utils::capture.output(
  sessionInfo(),
  file = session_file
)

message("[SAVE] ", session_file)


# ------------------------------------------------------------
# 23. FINAL REPORT
# ------------------------------------------------------------

message("")
message("==============================================")
message("SCRIPT 23 - ENGLE-GRANGER COMPLETED")
message("==============================================")

message(
  "Estimated elasticity (beta): ",
  round(beta_hat, 6)
)

message(
  "Residual ADF statistic: ",
  round(observed_adf$statistic, 6)
)

message(
  "Selected ADF lag: ",
  observed_adf$lag
)

message(
  "Selected VAR lag: ",
  selected_var_lag
)

message(
  "Bootstrap p-value: ",
  round(bootstrap_p_value, 6)
)

message(
  "Bootstrap Monte Carlo SE: ",
  round(bootstrap_mcse, 6)
)

message(
  "5% bootstrap critical value: ",
  round(bootstrap_critical_values[2], 6)
)

message("")
message("[DECISION] ", decision)
message("")
message(
  "[NOTE] The bootstrap p-value is conditional on the ",
  "bivariate VAR-sieve null and its innovation diagnostics."
)

message(
  "[NOTE] No conventional univariate ADF critical values ",
  "were used for the estimated cointegrating residuals."
)

message(
  "[NOTE] First-stage OLS coefficient p-values are ",
  "descriptive and are not the cointegration test."
)

message(
  "[NOTE] No Johansen test or VECM was estimated."
)

message(
  "[NOTE] Failure to reject is not proof of absence ",
  "of cointegration."
)

message("==============================================")
