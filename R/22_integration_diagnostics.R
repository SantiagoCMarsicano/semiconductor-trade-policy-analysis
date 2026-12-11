# ============================================================
# SEMICONDUCTORS II
# R/22_integration_diagnostics.R
#
# PHASE 4 - INTEGRATION DIAGNOSTICS
#
# Research question:
# Are China and Asia Pacific Other semiconductor sales
# compatible with the same order of integration?
#
# Primary sample: 2015Q1-2024Q4 (40 quarters)
# Data: SIA fixed +12-month vintage
#
# This script does NOT estimate cointegration or a VECM.
#
# BLOCKS:
# 1. Configuration and data validation
# 2. Graphical inspection
# 3. Formal integration tests
# 4. Fixed-break sensitivity and ADF residual diagnostics
# 5. Fixed-vector log-ratio analysis (pending)
# 6. Synthesis and decision (pending)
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
  "integration22"
)

figure_dir <- file.path(
  "output",
  "figures",
  "EN", "phase4",
  "integration22"
)

if (!file.exists(input_file)) {
  stop("Missing input file: ", input_file)
}

dir.create(table_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(figure_dir, recursive = TRUE, showWarnings = FALSE)


# ------------------------------------------------------------
# 2. HELPER FUNCTIONS
# ------------------------------------------------------------

read_data <- function(path) {
  utils::read.csv(
    path,
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
}

require_cols <- function(data, columns, name) {
  missing <- setdiff(columns, names(data))

  if (length(missing) > 0L) {
    stop(
      name,
      ": missing columns: ",
      paste(missing, collapse = ", ")
    )
  }
}


# ------------------------------------------------------------
# 3. LOAD QUARTERLY DATA
# ------------------------------------------------------------

message("[LOAD] Reading quarterly semiconductor series")

quarterly <- read_data(input_file)

required_columns <- c(
  "quarter",
  "quarter_end_date",
  "series",
  "source",
  "vintage",
  "quarterly_sales_usd_billions"
)

require_cols(quarterly, required_columns, "Quarterly dataset")

quarterly$quarter <- as.character(quarterly$quarter)
quarterly$quarter_end_date <- as.Date(quarterly$quarter_end_date)
quarterly$quarterly_sales_usd_billions <- as.numeric(
  quarterly$quarterly_sales_usd_billions
)

message(
  "[INFO] Available sources: ",
  paste(unique(quarterly$source), collapse = ", ")
)


# ------------------------------------------------------------
# 4. SELECT HOMOGENEOUS SIA VINTAGE
# ------------------------------------------------------------

primary <- quarterly[
  quarterly$source == "SIA_vintage12m" &
    quarterly$series %in% c("China", "Asia Pacific Other"),
  ,
  drop = FALSE
]

if (nrow(primary) == 0L) {
  stop("No observations found for SIA_vintage12m.")
}


# ------------------------------------------------------------
# 5. DEFINE PRIMARY SAMPLE
# ------------------------------------------------------------

expected_quarters <- unlist(
  lapply(
    2015:2024,
    function(year) paste0(year, "Q", 1:4)
  ),
  use.names = FALSE
)

get_primary_series <- function(series_name) {
  x <- primary[
    primary$series == series_name,
    ,
    drop = FALSE
  ]

  if (anyDuplicated(x$quarter)) {
    stop("Duplicated quarters detected in ", series_name)
  }

  x <- x[match(expected_quarters, x$quarter), , drop = FALSE]

  if (nrow(x) != 40L || anyNA(x$quarter)) {
    stop(series_name, ": expected exactly 40 consecutive quarters.")
  }

  if (
    anyNA(x$quarter_end_date) ||
    any(!is.finite(x$quarterly_sales_usd_billions)) ||
    any(x$quarterly_sales_usd_billions <= 0)
  ) {
    stop("Invalid dates or sales values in ", series_name)
  }

  if (!all(x$vintage == "plus_12_months")) {
    stop("Unexpected vintage in ", series_name)
  }

  x
}

china <- get_primary_series("China")
ap_other <- get_primary_series("Asia Pacific Other")


# ------------------------------------------------------------
# 6. VERIFY TEMPORAL AND VINTAGE ALIGNMENT
# ------------------------------------------------------------

if (!identical(china$quarter, ap_other$quarter)) {
  stop("China and AP Other quarters are not aligned.")
}

if (!identical(china$quarter_end_date, ap_other$quarter_end_date)) {
  stop("China and AP Other dates are not aligned.")
}

if (!identical(china$vintage, ap_other$vintage)) {
  stop("China and AP Other vintages are not aligned.")
}


# ------------------------------------------------------------
# 7. CONSTRUCT ANALYSIS DATASET
# ------------------------------------------------------------

analysis_data <- data.frame(
  quarter = china$quarter,
  quarter_end_date = china$quarter_end_date,
  china_sales = china$quarterly_sales_usd_billions,
  ap_other_sales = ap_other$quarterly_sales_usd_billions,
  log_china = log(china$quarterly_sales_usd_billions),
  log_ap_other = log(ap_other$quarterly_sales_usd_billions),
  log_ratio = log(
    china$quarterly_sales_usd_billions /
      ap_other$quarterly_sales_usd_billions
  ),
  stringsAsFactors = FALSE
)


# ------------------------------------------------------------
# 8. PREPARE QUARTERLY DETERMINISTIC COMPONENTS
# ------------------------------------------------------------

analysis_data$year <- as.integer(
  sub("Q[1-4]$", "", analysis_data$quarter)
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


# ------------------------------------------------------------
# 9. INITIAL VALIDATION REPORT
# ------------------------------------------------------------

message("[VALIDATION] Primary sample successfully constructed")
message("Observations: ", nrow(analysis_data))
message("First quarter: ", analysis_data$quarter[1])
message("Last quarter: ", tail(analysis_data$quarter, 1))
message("Vintage: ", paste(unique(china$vintage), collapse = ", "))
message("[DONE] Script 22 - Block 1")

print(head(analysis_data, 6))

print(
  summary(
    analysis_data[
      ,
      c(
        "china_sales",
        "ap_other_sales",
        "log_china",
        "log_ap_other",
        "log_ratio"
      )
    ]
  )
)


# ------------------------------------------------------------
# 10. CONSTRUCT QUARTERLY TIME SERIES
# ------------------------------------------------------------

ts_china <- ts(
  analysis_data$log_china,
  start = c(2015, 1),
  frequency = 4
)

ts_ap_other <- ts(
  analysis_data$log_ap_other,
  start = c(2015, 1),
  frequency = 4
)

ts_log_ratio <- ts(
  analysis_data$log_ratio,
  start = c(2015, 1),
  frequency = 4
)

# First differences
d_china <- diff(ts_china)
d_ap_other <- diff(ts_ap_other)
d_log_ratio <- diff(ts_log_ratio)


# ------------------------------------------------------------
# 11. GRAPHICAL INSPECTION
# ------------------------------------------------------------

plot_integration_series <- function() {
  old_par <- par(no.readonly = TRUE)
  on.exit(par(old_par))

  par(
    mfrow = c(3, 2),
    mar = c(3, 4, 3, 1)
  )

  # CHINA
  plot(
    ts_china,
    main = "China - Log sales",
    ylab = "Log sales",
    xlab = "Year"
  )

  plot(
    d_china,
    main = "China - First differences",
    ylab = "Change in log sales",
    xlab = "Year"
  )
  abline(h = 0, lty = 2)

  # ASIA PACIFIC OTHER
  plot(
    ts_ap_other,
    main = "Asia Pacific Other - Log sales",
    ylab = "Log sales",
    xlab = "Year"
  )

  plot(
    d_ap_other,
    main = "Asia Pacific Other - First differences",
    ylab = "Change in log sales",
    xlab = "Year"
  )
  abline(h = 0, lty = 2)

  # RELATIVE POSITION
  plot(
    ts_log_ratio,
    main = "China / AP Other - Log ratio",
    ylab = "Log ratio",
    xlab = "Year"
  )

  plot(
    d_log_ratio,
    main = "China / AP Other - First differences",
    ylab = "Change in log ratio",
    xlab = "Year"
  )
  abline(h = 0, lty = 2)
}


# ------------------------------------------------------------
# 12. DISPLAY AND EXPORT FIGURE
# ------------------------------------------------------------

plot_integration_series()

png(
  filename = file.path(
    figure_dir,
    "fig01_integration_inspection.png"
  ),
  width = 1800,
  height = 1500,
  res = 200
)

plot_integration_series()
dev.off()

message(
  "[SAVE] ",
  file.path(figure_dir, "fig01_integration_inspection.png")
)

message("[DONE] Script 22 - Block 2")



# ============================================================
# BLOCK 3 - FORMAL INTEGRATION TESTS
#
# Primary: Seasonal ADF with residual-bootstrap p-values
# Complementary: PP and KPSS on seasonally adjusted series
#
# Sample: 2015Q1-2024Q4
# Maximum ADF lag: 4
# ADF lag selection: BIC
# Bootstrap replications: 999
# ============================================================


# ------------------------------------------------------------
# 13. CONFIGURATION
# ------------------------------------------------------------

if (!requireNamespace("urca", quietly = TRUE)) {
  stop(
    "Package 'urca' is required. ",
    "Run install.packages('urca') and execute again."
  )
}

MAX_LAG <- 4L
B_BOOT <- 999L
BOOT_SEED <- 20261210L

set.seed(BOOT_SEED)

message("[BLOCK 3] Starting formal integration tests")


# ------------------------------------------------------------
# 14. DEFINE SIX TEST SERIES
# ------------------------------------------------------------

series_specs <- list(

  list(
    name = "China",
    transformation = "log_level",
    y = analysis_data$log_china,
    season = analysis_data$season,
    time = analysis_data$time_index,
    deterministic = "trend"
  ),

  list(
    name = "AP_Other",
    transformation = "log_level",
    y = analysis_data$log_ap_other,
    season = analysis_data$season,
    time = analysis_data$time_index,
    deterministic = "trend"
  ),

  list(
    name = "China_AP_Other",
    transformation = "log_ratio",
    y = analysis_data$log_ratio,
    season = analysis_data$season,
    time = analysis_data$time_index,
    deterministic = "constant"
  ),

  list(
    name = "China",
    transformation = "first_difference",
    y = diff(analysis_data$log_china),
    season = analysis_data$season[-1],
    time = analysis_data$time_index[-1],
    deterministic = "constant"
  ),

  list(
    name = "AP_Other",
    transformation = "first_difference",
    y = diff(analysis_data$log_ap_other),
    season = analysis_data$season[-1],
    time = analysis_data$time_index[-1],
    deterministic = "constant"
  ),

  list(
    name = "China_AP_Other",
    transformation = "first_difference",
    y = diff(analysis_data$log_ratio),
    season = analysis_data$season[-1],
    time = analysis_data$time_index[-1],
    deterministic = "constant"
  )
)

# Validate that each test series is aligned with its seasonal and time indexes.
for (sp in series_specs) {
  if (
    length(sp$y) != length(sp$season) ||
    length(sp$y) != length(sp$time)
  ) {
    stop(
      "Inconsistent ADF input lengths for ",
      sp$name,
      " - ",
      sp$transformation,
      "."
    )
  }
}


# ------------------------------------------------------------
# 15. ADF DATA CONSTRUCTION
# ------------------------------------------------------------

make_adf_data <- function(
    y,
    season,
    time_index,
    deterministic,
    max_lag
) {

  n <- length(y)

  if (n <= max_lag + 2L) {
    stop(
      "Insufficient observations for ADF regression: ",
      n,
      " observations with maximum lag ",
      max_lag,
      "."
    )
  }

  if (
    length(season) != n ||
    length(time_index) != n
  ) {
    stop("ADF inputs have inconsistent lengths.")
  }

  season_levels <- if (is.factor(season)) {
    levels(season)
  } else {
    sort(unique(as.character(season)))
  }

  season <- factor(
    as.character(season),
    levels = season_levels
  )

  dy <- diff(y)

  # Same effective sample for every candidate lag.
  t_idx <- seq.int(max_lag + 2L, n)

  dat <- data.frame(
    dy = dy[t_idx - 1L],
    y_lag = y[t_idx - 1L],
    season = factor(
      season[t_idx],
      levels = season_levels
    ),
    trend = time_index[t_idx] - mean(time_index),
    t_original = t_idx
  )

  for (j in seq_len(max_lag)) {

    dat[[paste0("dlag", j)]] <-
      dy[t_idx - j - 1L]
  }

  dat
}


# ------------------------------------------------------------
# 16. ADF REGRESSION AND BIC LAG SELECTION
# ------------------------------------------------------------

fit_adf_bic <- function(
    y,
    season,
    time_index,
    deterministic,
    max_lag
) {

  dat <- make_adf_data(
    y,
    season,
    time_index,
    deterministic,
    max_lag
  )

  candidates <- lapply(
    0:max_lag,
    function(p) {

      rhs <- c(
        "y_lag",
        "season"
      )

      if (deterministic == "trend") {
        rhs <- c(rhs, "trend")
      }

      if (p > 0L) {
        rhs <- c(
          rhs,
          paste0("dlag", seq_len(p))
        )
      }

      lm(
        reformulate(rhs, response = "dy"),
        data = dat
      )
    }
  )

  bic_values <- vapply(
    candidates,
    BIC,
    numeric(1)
  )

  best_index <- which.min(bic_values)

  best_fit <- candidates[[best_index]]

  best_lag <- best_index - 1L

  coefficient_table <- summary(
    best_fit
  )$coefficients

  adf_statistic <- coefficient_table[
    "y_lag",
    "t value"
  ]

  list(
    fit = best_fit,
    lag = best_lag,
    statistic = as.numeric(adf_statistic),
    bic = bic_values[best_index],
    data = dat
  )
}


# ------------------------------------------------------------
# 17. RESIDUAL BOOTSTRAP UNDER UNIT ROOT NULL
# ------------------------------------------------------------

bootstrap_adf <- function(
    y,
    season,
    time_index,
    deterministic,
    max_lag,
    B
) {

  observed <- fit_adf_bic(
    y,
    season,
    time_index,
    deterministic,
    max_lag
  )

  p <- observed$lag

  season_levels <- if (is.factor(season)) {
    levels(season)
  } else {
    sort(unique(as.character(season)))
  }

  season <- factor(
    as.character(season),
    levels = season_levels
  )

  # Restricted model under H0:
  # gamma = 0, so the lagged level is excluded.

  null_rhs <- "season"

  if (deterministic == "trend") {
    null_rhs <- c(null_rhs, "trend")
  }

  if (p > 0L) {
    null_rhs <- c(
      null_rhs,
      paste0("dlag", seq_len(p))
    )
  }

  null_fit <- lm(
    reformulate(null_rhs, response = "dy"),
    data = observed$data
  )

  innovation_pool <- residuals(null_fit)

  innovation_pool <- innovation_pool -
    mean(innovation_pool)

  n <- length(y)

  initial_n <- max_lag + 1L

  if (initial_n >= n) {
    stop("Insufficient observations for bootstrap.")
  }

  bootstrap_statistics <- numeric(B)

  for (b in seq_len(B)) {

    y_star <- numeric(n)

    # Condition on the initial observations.
    y_star[seq_len(initial_n)] <-
      y[seq_len(initial_n)]

    dy_star <- diff(y_star)

    innovations <- sample(
      innovation_pool,
      size = nrow(observed$data),
      replace = TRUE
    )

    for (r in seq_len(nrow(observed$data))) {

      t <- observed$data$t_original[r]

      newdata <- data.frame(
        season = factor(
          as.character(season[t]),
          levels = season_levels
        ),
        trend = time_index[t] - mean(time_index)
      )

      if (p > 0L) {

        for (j in seq_len(p)) {

          newdata[[paste0("dlag", j)]] <-
            dy_star[t - j - 1L]
        }
      }

      conditional_mean <- as.numeric(
        predict(null_fit, newdata = newdata)
      )

      dy_star[t - 1L] <-
        conditional_mean + innovations[r]

      y_star[t] <-
        y_star[t - 1L] + dy_star[t - 1L]
    }

    bootstrap_fit <- fit_adf_bic(
      y_star,
      season,
      time_index,
      deterministic,
      max_lag
    )

    bootstrap_statistics[b] <-
      bootstrap_fit$statistic
  }

  # Left-tail empirical bootstrap p-value.
  bootstrap_p <- (
    1 + sum(
      bootstrap_statistics <= observed$statistic
    )
  ) / (B + 1)

  list(
    observed = observed,
    p_value = bootstrap_p,
    mcse = sqrt(
      bootstrap_p * (1 - bootstrap_p) / (B + 1)
    )
  )
}


# ------------------------------------------------------------
# 18. RUN SEASONAL ADF TESTS
# ------------------------------------------------------------

adf_results_list <- vector(
  "list",
  length(series_specs)
)

for (i in seq_along(series_specs)) {

  sp <- series_specs[[i]]

  message(
    "[ADF] ",
    sp$name,
    " - ",
    sp$transformation
  )

  result <- bootstrap_adf(
    y = sp$y,
    season = sp$season,
    time_index = sp$time,
    deterministic = sp$deterministic,
    max_lag = MAX_LAG,
    B = B_BOOT
  )

  adf_results_list[[i]] <- data.frame(

    series = sp$name,

    transformation = sp$transformation,

    deterministic = sp$deterministic,

    observations = length(sp$y),

    selected_lag = result$observed$lag,

    adf_statistic = result$observed$statistic,

    BIC = result$observed$bic,

    bootstrap_p_value = result$p_value,

    bootstrap_MCSE = result$mcse,

    bootstrap_reject_5pct =
      result$p_value < 0.05,

    bootstrap_reject_10pct =
      result$p_value < 0.10,

    replications = B_BOOT,

    stringsAsFactors = FALSE
  )
}

adf_results <- do.call(
  rbind,
  adf_results_list
)

write.csv(
  adf_results,
  file.path(
    table_dir,
    "01_adf_seasonal_bootstrap.csv"
  ),
  row.names = FALSE
)

message(
  "[SAVE] 01_adf_seasonal_bootstrap.csv"
)

print(adf_results)


# ------------------------------------------------------------
# 19. SEASONAL ADJUSTMENT FOR PP AND KPSS
# ------------------------------------------------------------

seasonal_adjust <- function(
    y,
    season,
    time_index
) {

  dat <- data.frame(
    y = as.numeric(y),
    time = as.numeric(time_index),
    season = factor(
      as.character(season),
      levels = levels(analysis_data$season)
    )
  )

  # Estimate seasonal effects controlling for a linear trend.
  fit <- lm(
    y ~ time + season,
    data = dat
  )

  seasonal_matrix <- model.matrix(
    ~ season,
    data = dat
  )

  seasonal_terms <- colnames(
    seasonal_matrix
  )[-1]

  seasonal_coefficients <- coef(fit)[
    seasonal_terms
  ]

  seasonal_component <- as.numeric(
    seasonal_matrix[
      ,
      seasonal_terms,
      drop = FALSE
    ] %*% seasonal_coefficients
  )

  adjusted <- y - seasonal_component

  list(
    adjusted = as.numeric(adjusted),
    seasonal_component = seasonal_component
  )
}


# ------------------------------------------------------------
# 20. EXTRACT URCA TEST STATISTICS
# ------------------------------------------------------------

extract_urca <- function(
    object,
    test_name,
    series_name,
    transformation,
    model
) {

  statistic <- as.numeric(
    object@teststat[1]
  )

  critical_values <- as.matrix(
    object@cval
  )[1, ]

  critical_1 <- as.numeric(
    critical_values["1pct"]
  )

  critical_5 <- as.numeric(
    critical_values["5pct"]
  )

  critical_10 <- as.numeric(
    critical_values["10pct"]
  )

  # PP rejects in the left tail.
  # KPSS rejects in the right tail.

  reject_5 <- if (test_name == "PP") {
    statistic < critical_5
  } else {
    statistic > critical_5
  }

  data.frame(

    series = series_name,

    transformation = transformation,

    test = test_name,

    deterministic_model = model,

    statistic = statistic,

    critical_1pct = critical_1,

    critical_5pct = critical_5,

    critical_10pct = critical_10,

    reject_null_5pct = reject_5,

    stringsAsFactors = FALSE
  )
}


# ------------------------------------------------------------
# 21. RUN PP AND KPSS
# ------------------------------------------------------------

pp_kpss_results_list <- list()

adjusted_series_list <- list()

counter <- 1L

for (i in seq_along(series_specs)) {

  sp <- series_specs[[i]]

  message(
    "[PP/KPSS] ",
    sp$name,
    " - ",
    sp$transformation
  )

  adjusted <- seasonal_adjust(
    sp$y,
    sp$season,
    sp$time
  )

  y_sa <- adjusted$adjusted

  if (length(y_sa) != length(sp$y)) {
    stop(
      "Seasonal adjustment changed the series length for ",
      sp$name,
      " - ",
      sp$transformation,
      "."
    )
  }

  model <- if (
    sp$deterministic == "trend"
  ) {
    "trend"
  } else {
    "constant"
  }

  # Phillips-Perron
  pp_test <- urca::ur.pp(
    y_sa,
    type = "Z-tau",
    model = model,
    lags = "short"
  )

  # KPSS
  kpss_type <- if (
    sp$deterministic == "trend"
  ) {
    "tau"
  } else {
    "mu"
  }

  kpss_test <- urca::ur.kpss(
    y_sa,
    type = kpss_type,
    lags = "short"
  )

  pp_kpss_results_list[[counter]] <-
    extract_urca(
      pp_test,
      "PP",
      sp$name,
      sp$transformation,
      model
    )

  counter <- counter + 1L

  pp_kpss_results_list[[counter]] <-
    extract_urca(
      kpss_test,
      "KPSS",
      sp$name,
      sp$transformation,
      model
    )

  counter <- counter + 1L

  # Align quarter labels with the actual length of the series.
  # Both log levels and the log ratio contain 40 observations;
  # first differences contain 39 observations.
  quarter_vector <- switch(
    sp$transformation,
    log_level = analysis_data$quarter,
    log_ratio = analysis_data$quarter,
    first_difference = analysis_data$quarter[-1L],
    stop(
      "Unsupported transformation in adjusted-series export: ",
      sp$transformation
    )
  )

  if (length(quarter_vector) != length(y_sa)) {
    stop(
      "Quarter/series length mismatch for ",
      sp$name,
      " - ",
      sp$transformation,
      ": ",
      length(quarter_vector),
      " quarter labels versus ",
      length(y_sa),
      " adjusted observations."
    )
  }

  adjusted_series_list[[i]] <- data.frame(
    quarter = quarter_vector,
    series = sp$name,
    transformation = sp$transformation,
    seasonally_adjusted = y_sa,
    stringsAsFactors = FALSE
  )
}

pp_kpss_results <- do.call(
  rbind,
  pp_kpss_results_list
)

adjusted_series <- do.call(
  rbind,
  adjusted_series_list
)


# ------------------------------------------------------------
# 22. EXPORT COMPLEMENTARY TESTS
# ------------------------------------------------------------

write.csv(
  pp_kpss_results,
  file.path(
    table_dir,
    "02_pp_kpss_seasonally_adjusted.csv"
  ),
  row.names = FALSE
)

write.csv(
  adjusted_series,
  file.path(
    table_dir,
    "03_seasonally_adjusted_series.csv"
  ),
  row.names = FALSE
)

message(
  "[SAVE] 02_pp_kpss_seasonally_adjusted.csv"
)

message(
  "[SAVE] 03_seasonally_adjusted_series.csv"
)

print(pp_kpss_results)


# ------------------------------------------------------------
# 23. METHODOLOGICAL NOTES
# ------------------------------------------------------------

message("")
message("==============================================")
message("BLOCK 3 COMPLETED")
message("==============================================")

message(
  "ADF: seasonal dummies, BIC lag selection, ",
  B_BOOT,
  " bootstrap replications."
)

message(
  "PP/KPSS: complementary tests on seasonally ",
  "adjusted series."
)

message(
  "No structural-break correction has been applied."
)

message(
  "The 2018Q3 break sensitivity is reserved ",
  "for Block 4."
)

message(
  "All results are statistical evidence, ",
  "not causal effects."
)

message("==============================================")


# ============================================================
# BLOCK 4 - FIXED-BREAK SENSITIVITY AND ADF RESIDUAL DIAGNOSTICS
#
# Objective:
# Assess whether the log-ratio integration diagnosis changes
# when a known change in drift is allowed from 2018Q3.
#
# Fixed date: 2018Q3 (defined before this sensitivity analysis)
# No retrospective search over break dates is performed.
#
# A step dummy in the first-difference ADF regression represents
# a change in the drift of the log-ratio, i.e. a change in the
# slope of the log-ratio in levels (piecewise-linear trend).
#
# The bootstrap is an IID residual bootstrap under the
# restricted unit-root model. Its interpretation is conditional
# on residual diagnostics: serial correlation undermines this
# calibration and must be reported as a limitation.
# ============================================================


# ------------------------------------------------------------
# 24. CONFIGURATION
# ------------------------------------------------------------

BREAK_QUARTER <- "2018Q3"

message("")
message("[BLOCK 4] Starting fixed-break sensitivity")


# ------------------------------------------------------------
# 25. RESIDUAL DIAGNOSTICS FOR BLOCK 3
# ------------------------------------------------------------

make_restricted_null_fit <- function(
    observed,
    deterministic
) {

  rhs <- "season"

  if (deterministic == "trend") {
    rhs <- c(rhs, "trend")
  }

  if (observed$lag > 0L) {
    rhs <- c(
      rhs,
      paste0("dlag", seq_len(observed$lag))
    )
  }

  lm(
    reformulate(rhs, response = "dy"),
    data = observed$data
  )
}


residual_diagnostic_row <- function(
    residuals_vector,
    specification,
    series_name,
    transformation,
    residual_source,
    selected_lag
) {

  e <- as.numeric(residuals_vector)
  e <- e[is.finite(e)]

  if (length(e) <= 8L) {
    stop(
      "Too few residuals for Ljung-Box diagnostics: ",
      specification,
      " / ",
      series_name
    )
  }

  acf_values <- as.numeric(
    stats::acf(
      e,
      lag.max = 4L,
      plot = FALSE
    )$acf
  )[2:5]

  lb_lag <- 8L
  lb_fitdf <- min(selected_lag, lb_lag - 1L)

  lb <- stats::Box.test(
    e,
    lag = lb_lag,
    type = "Ljung-Box",
    fitdf = lb_fitdf
  )

  data.frame(
    specification = specification,
    series = series_name,
    transformation = transformation,
    residual_source = residual_source,
    selected_lag = selected_lag,
    residual_n = length(e),
    acf_lag1 = acf_values[1],
    acf_lag2 = acf_values[2],
    acf_lag3 = acf_values[3],
    acf_lag4 = acf_values[4],
    ljung_box_lag8_statistic = as.numeric(lb$statistic),
    ljung_box_lag8_df = as.numeric(lb$parameter),
    ljung_box_lag8_p = lb$p.value,
    iid_bootstrap_warning = is.finite(lb$p.value) && lb$p.value < 0.05,
    stringsAsFactors = FALSE
  )
}


residual_diagnostics_list <- list()
residual_counter <- 1L

for (sp in series_specs) {

  observed <- fit_adf_bic(
    y = sp$y,
    season = sp$season,
    time_index = sp$time,
    deterministic = sp$deterministic,
    max_lag = MAX_LAG
  )

  null_fit <- make_restricted_null_fit(
    observed,
    sp$deterministic
  )

  residual_diagnostics_list[[residual_counter]] <-
    residual_diagnostic_row(
      residuals(observed$fit),
      "block3_original",
      sp$name,
      sp$transformation,
      "ADF alternative model",
      observed$lag
    )

  residual_counter <- residual_counter + 1L

  residual_diagnostics_list[[residual_counter]] <-
    residual_diagnostic_row(
      residuals(null_fit),
      "block3_original",
      sp$name,
      sp$transformation,
      "Restricted unit-root null model",
      observed$lag
    )

  residual_counter <- residual_counter + 1L
}


# ------------------------------------------------------------
# 26. ADF REGRESSION WITH A KNOWN CHANGE IN DRIFT
# ------------------------------------------------------------

make_adf_data_break <- function(
    y,
    season,
    quarter,
    break_quarter,
    max_lag
) {

  n <- length(y)

  if (
    length(season) != n ||
    length(quarter) != n
  ) {
    stop("Inconsistent input lengths in fixed-break ADF.")
  }

  break_index <- match(break_quarter, quarter)

  if (is.na(break_index)) {
    stop(
      "Break quarter not found in analysis sample: ",
      break_quarter
    )
  }

  if (n <= max_lag + 2L) {
    stop("Insufficient observations for fixed-break ADF.")
  }

  season_levels <- if (is.factor(season)) {
    levels(season)
  } else {
    sort(unique(as.character(season)))
  }

  season <- factor(
    as.character(season),
    levels = season_levels
  )

  dy <- diff(y)

  # Use the same effective sample for all candidate lag orders.
  t_idx <- seq.int(max_lag + 2L, n)

  dat <- data.frame(
    dy = dy[t_idx - 1L],
    y_lag = y[t_idx - 1L],
    season = factor(
      season[t_idx],
      levels = season_levels
    ),
    post_break = as.integer(
      seq_len(n)[t_idx] >= break_index
    ),
    t_original = t_idx
  )

  # Lagged first differences.
  for (j in seq_len(max_lag)) {
    dat[[paste0("dlag", j)]] <-
      dy[t_idx - j - 1L]
  }

  dat
}


fit_adf_bic_break <- function(
    y,
    season,
    quarter,
    break_quarter,
    max_lag
) {

  dat <- make_adf_data_break(
    y = y,
    season = season,
    quarter = quarter,
    break_quarter = break_quarter,
    max_lag = max_lag
  )

  candidates <- lapply(
    0:max_lag,
    function(p) {

      # A step in the first-difference equation allows
      # the drift/slope in the log-ratio level to change
      # from the pre-specified break quarter.
      rhs <- c(
        "y_lag",
        "season",
        "post_break"
      )

      if (p > 0L) {
        rhs <- c(
          rhs,
          paste0("dlag", seq_len(p))
        )
      }

      lm(
        reformulate(rhs, response = "dy"),
        data = dat
      )
    }
  )

  bic_values <- vapply(
    candidates,
    BIC,
    numeric(1)
  )

  best_index <- which.min(bic_values)
  best_fit <- candidates[[best_index]]
  best_lag <- best_index - 1L

  coefficient_table <- summary(best_fit)$coefficients

  list(
    fit = best_fit,
    lag = best_lag,
    statistic = as.numeric(
      coefficient_table["y_lag", "t value"]
    ),
    bic = bic_values[best_index],
    data = dat
  )
}


# ------------------------------------------------------------
# 27. FIXED-BREAK RESIDUAL BOOTSTRAP UNDER THE UNIT-ROOT NULL
# ------------------------------------------------------------

bootstrap_adf_break <- function(
    y,
    season,
    quarter,
    break_quarter,
    max_lag,
    B
) {

  observed <- fit_adf_bic_break(
    y = y,
    season = season,
    quarter = quarter,
    break_quarter = break_quarter,
    max_lag = max_lag
  )

  p <- observed$lag
  break_index <- match(break_quarter, quarter)

  if (is.na(break_index)) {
    stop("Break quarter not found in bootstrap sample.")
  }

  season_levels <- if (is.factor(season)) {
    levels(season)
  } else {
    sort(unique(as.character(season)))
  }

  season <- factor(
    as.character(season),
    levels = season_levels
  )

  # Restricted null: omit y_lag but retain the seasonal
  # dummies, the fixed post-break drift dummy and selected
  # lagged first differences.

  null_rhs <- c(
    "season",
    "post_break"
  )

  if (p > 0L) {
    null_rhs <- c(
      null_rhs,
      paste0("dlag", seq_len(p))
    )
  }

  null_fit <- lm(
    reformulate(null_rhs, response = "dy"),
    data = observed$data
  )

  innovation_pool <- residuals(null_fit)
  innovation_pool <- innovation_pool - mean(innovation_pool)

  if (
    length(innovation_pool) < 10L ||
    any(!is.finite(innovation_pool))
  ) {
    stop("Invalid innovation pool in fixed-break bootstrap.")
  }

  n <- length(y)
  initial_n <- max_lag + 1L

  if (initial_n >= n) {
    stop("Insufficient observations for fixed-break bootstrap.")
  }

  bootstrap_statistics <- numeric(B)

  for (b in seq_len(B)) {

    y_star <- numeric(n)

    # Condition on the initial observations.
    y_star[seq_len(initial_n)] <-
      y[seq_len(initial_n)]

    dy_star <- diff(y_star)

    innovations <- sample(
      innovation_pool,
      size = nrow(observed$data),
      replace = TRUE
    )

    for (r in seq_len(nrow(observed$data))) {

      t <- observed$data$t_original[r]

      newdata <- data.frame(
        season = factor(
          as.character(season[t]),
          levels = season_levels
        ),
        post_break = as.integer(t >= break_index)
      )

      if (p > 0L) {
        for (j in seq_len(p)) {
          newdata[[paste0("dlag", j)]] <-
            dy_star[t - j - 1L]
        }
      }

      conditional_mean <- as.numeric(
        predict(null_fit, newdata = newdata)
      )

      dy_star[t - 1L] <-
        conditional_mean + innovations[r]

      y_star[t] <-
        y_star[t - 1L] + dy_star[t - 1L]
    }

    bootstrap_fit <- fit_adf_bic_break(
      y = y_star,
      season = season,
      quarter = quarter,
      break_quarter = break_quarter,
      max_lag = max_lag
    )

    bootstrap_statistics[b] <-
      bootstrap_fit$statistic
  }

  bootstrap_p <- (
    1 + sum(
      bootstrap_statistics <= observed$statistic
    )
  ) / (B + 1)

  list(
    observed = observed,
    null_fit = null_fit,
    p_value = bootstrap_p,
    mcse = sqrt(
      bootstrap_p * (1 - bootstrap_p) / (B + 1)
    )
  )
}


# ------------------------------------------------------------
# 28. RUN LOG-RATIO SENSITIVITY SPECIFICATIONS
# ------------------------------------------------------------

ratio_y <- analysis_data$log_ratio
ratio_season <- analysis_data$season
ratio_time <- analysis_data$time_index
ratio_quarter <- analysis_data$quarter

# Keep the bootstrap reproducible and separate from Block 3.
set.seed(BOOT_SEED + 1L)


# 28A. Linear trend, without a structural break.
message("[ADF] Log-ratio - seasonal dummies + linear trend")

ratio_trend_result <- bootstrap_adf(
  y = ratio_y,
  season = ratio_season,
  time_index = ratio_time,
  deterministic = "trend",
  max_lag = MAX_LAG,
  B = B_BOOT
)


# 28B. Piecewise-linear deterministic trend in levels,
# represented by a fixed step in the first-difference equation.
message(
  "[ADF] Log-ratio - fixed change in drift at ",
  BREAK_QUARTER
)

ratio_break_result <- bootstrap_adf_break(
  y = ratio_y,
  season = ratio_season,
  quarter = ratio_quarter,
  break_quarter = BREAK_QUARTER,
  max_lag = MAX_LAG,
  B = B_BOOT
)


# ------------------------------------------------------------
# 29. RESIDUAL DIAGNOSTICS FOR BLOCK 4 SPECIFICATIONS
# ------------------------------------------------------------

residual_diagnostics_list[[residual_counter]] <-
  residual_diagnostic_row(
    residuals(ratio_trend_result$observed$fit),
    "block4_linear_trend",
    "China_AP_Other",
    "log_ratio",
    "ADF alternative model",
    ratio_trend_result$observed$lag
  )

residual_counter <- residual_counter + 1L

ratio_trend_null <- make_restricted_null_fit(
  ratio_trend_result$observed,
  "trend"
)

residual_diagnostics_list[[residual_counter]] <-
  residual_diagnostic_row(
    residuals(ratio_trend_null),
    "block4_linear_trend",
    "China_AP_Other",
    "log_ratio",
    "Restricted unit-root null model",
    ratio_trend_result$observed$lag
  )

residual_counter <- residual_counter + 1L

residual_diagnostics_list[[residual_counter]] <-
  residual_diagnostic_row(
    residuals(ratio_break_result$observed$fit),
    "block4_fixed_break_2018Q3",
    "China_AP_Other",
    "log_ratio",
    "ADF alternative model",
    ratio_break_result$observed$lag
  )

residual_counter <- residual_counter + 1L

residual_diagnostics_list[[residual_counter]] <-
  residual_diagnostic_row(
    residuals(ratio_break_result$null_fit),
    "block4_fixed_break_2018Q3",
    "China_AP_Other",
    "log_ratio",
    "Restricted unit-root null model",
    ratio_break_result$observed$lag
  )

residual_diagnostics <- do.call(
  rbind,
  residual_diagnostics_list
)

write.csv(
  residual_diagnostics,
  file.path(
    table_dir,
    "04_adf_residual_diagnostics.csv"
  ),
  row.names = FALSE
)

message("[SAVE] 04_adf_residual_diagnostics.csv")
print(residual_diagnostics)


# ------------------------------------------------------------
# 30. COMPARE THE THREE LOG-RATIO SPECIFICATIONS
# ------------------------------------------------------------

baseline <- adf_results[
  adf_results$series == "China_AP_Other" &
    adf_results$transformation == "log_ratio",
  ,
  drop = FALSE
]

if (nrow(baseline) != 1L) {
  stop(
    "Could not identify the original Block 3 log-ratio result."
  )
}


make_comparison_row <- function(
    specification,
    deterministic_terms,
    break_quarter,
    observed,
    p_value,
    mcse
) {

  data.frame(
    specification = specification,
    deterministic_terms = deterministic_terms,
    break_quarter = break_quarter,
    observations = length(ratio_y),
    selected_lag = observed$lag,
    adf_statistic = observed$statistic,
    BIC = observed$bic,
    bootstrap_p_value = p_value,
    bootstrap_MCSE = mcse,
    reject_5pct = p_value < 0.05,
    reject_10pct = p_value < 0.10,
    replications = B_BOOT,
    stringsAsFactors = FALSE
  )
}


comparison <- rbind(

  data.frame(
    specification = "Block 3 - original",
    deterministic_terms = "Seasonal dummies + constant",
    break_quarter = NA_character_,
    observations = baseline$observations,
    selected_lag = baseline$selected_lag,
    adf_statistic = baseline$adf_statistic,
    BIC = baseline$BIC,
    bootstrap_p_value = baseline$bootstrap_p_value,
    bootstrap_MCSE = baseline$bootstrap_MCSE,
    reject_5pct = baseline$bootstrap_reject_5pct,
    reject_10pct = baseline$bootstrap_reject_10pct,
    replications = baseline$replications,
    stringsAsFactors = FALSE
  ),

  make_comparison_row(
    specification = "Block 4A - linear trend, no break",
    deterministic_terms = "Seasonal dummies + linear trend",
    break_quarter = NA_character_,
    observed = ratio_trend_result$observed,
    p_value = ratio_trend_result$p_value,
    mcse = ratio_trend_result$mcse
  ),

  make_comparison_row(
    specification = "Block 4B - fixed change in drift",
    deterministic_terms = "Seasonal dummies + post-break step",
    break_quarter = BREAK_QUARTER,
    observed = ratio_break_result$observed,
    p_value = ratio_break_result$p_value,
    mcse = ratio_break_result$mcse
  )
)


write.csv(
  comparison,
  file.path(
    table_dir,
    "05_log_ratio_break_sensitivity.csv"
  ),
  row.names = FALSE
)

message("[SAVE] 05_log_ratio_break_sensitivity.csv")
print(comparison)


# ------------------------------------------------------------
# 31. EXPORT FIXED-BREAK MODEL COEFFICIENTS
#
# The OLS p-values in this table describe individual regression
# coefficients. They are not substitutes for the bootstrap ADF
# p-value and are not a separate formal test of cointegration.
# ------------------------------------------------------------

break_coefficients <- as.data.frame(
  summary(ratio_break_result$observed$fit)$coefficients
)

break_coefficients$term <- rownames(break_coefficients)
rownames(break_coefficients) <- NULL

names(break_coefficients) <- c(
  "estimate",
  "standard_error",
  "t_value",
  "ols_p_value",
  "term"
)

break_coefficients <- break_coefficients[
  ,
  c(
    "term",
    "estimate",
    "standard_error",
    "t_value",
    "ols_p_value"
  )
]

write.csv(
  break_coefficients,
  file.path(
    table_dir,
    "06_log_ratio_break_coefficients.csv"
  ),
  row.names = FALSE
)

message("[SAVE] 06_log_ratio_break_coefficients.csv")
message(
  "[NOTE] OLS coefficient p-values are descriptive; ",
  "use the bootstrap ADF result for the unit-root sensitivity."
)
print(break_coefficients)


# ------------------------------------------------------------
# 32. METHODOLOGICAL WARNINGS AND COMPLETION
# ------------------------------------------------------------

warning_count <- sum(
  residual_diagnostics$iid_bootstrap_warning,
  na.rm = TRUE
)

if (warning_count > 0L) {

  message(
    "[WARNING] ",
    warning_count,
    " residual diagnostics show Ljung-Box p < 0.05."
  )

  message(
    "IID residual-bootstrap p-values require caution; ",
    "the ADF lag structure may not have removed serial correlation."
  )

} else {

  message(
    "[INFO] No Ljung-Box rejection at 5% in the reported ",
    "residual diagnostics."
  )

  message(
    "This is not proof that innovations are independent."
  )
}


message("")
message("==============================================")
message("BLOCK 4 COMPLETED")
message("==============================================")
message("Fixed break date: ", BREAK_QUARTER)
message("No retrospective break-date search was performed.")
message(
  "A step in the differenced equation represents a change ",
  "in the drift/slope of the log-ratio in levels."
)
message(
  "The IID residual bootstrap is conditional on adequate ",
  "residual diagnostics."
)
message(
  "Results are sensitivity evidence, not proof of cointegration."
)
message("==============================================")
