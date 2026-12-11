# Semiconductors II
# 24_phase4_visualizations.R
# Phase 4 - Bilingual publication figures, using stored outputs only.
# No unit-root, cointegration, VAR, ECM or VECM estimation is performed.
# The English originals are preserved unless English export is requested.
# The adjusted series use the seasonal profile already saved by script 23.

run_script24 <- function(language = c("es", "en")) {
  language <- match.arg(language)
  es <- language == "es"
  tr <- function(en, spanish) if (es) spanish else en
  old_options <- options(OutDec = tr(".", ","))
  on.exit(options(old_options), add = TRUE)

  input <- "data/processed/quarterly_series_2010_2025.csv"
  tables <- "output/tables/phase4/integration23"
  figure_root <- if (es) "output/figures/informe_es/phase4" else "output/figures/phase4"

  read_table <- function(path, cols) {
    if (!file.exists(path)) stop("Missing stored input: ", path)
    x <- utils::read.csv(path, stringsAsFactors = FALSE)
    if (!all(cols %in% names(x))) {
      stop("Missing columns in ", path, ": ", paste(setdiff(cols, names(x)), collapse = ", "))
    }
    x
  }
  quarters <- paste0(rep(2015:2024, each = 4), "Q", rep(1:4, 10))
  seasons <- substring(quarters, 5)
  raw <- read_table(input, c("quarter", "quarter_end_date", "series", "source", "vintage", "quarterly_sales_usd_billions"))
  raw <- raw[raw$source == "SIA_vintage12m" & raw$vintage == "plus_12_months" & raw$quarter %in% quarters, ]
  select_series <- function(series) {
    x <- raw[raw$series == series, ]
    stopifnot(nrow(x) == 40L, !anyDuplicated(x$quarter))
    x <- x[match(quarters, x$quarter), ]
    stopifnot(identical(x$quarter, quarters), all(is.finite(x$quarterly_sales_usd_billions)), all(x$quarterly_sales_usd_billions > 0))
    x
  }
  china <- select_series("China")
  ap <- select_series("Asia Pacific Other")
  stopifnot(identical(china$quarter_end_date, ap$quarter_end_date))
  log_china <- log(china$quarterly_sales_usd_billions)
  log_ap <- log(ap$quarterly_sales_usd_billions)
  log_ratio <- log(china$quarterly_sales_usd_billions / ap$quarterly_sales_usd_billions)

  # Stored Engle-Granger residuals: fitted values = observed - residual.
  residuals <- read_table(file.path(tables, "07_cointegrating_residuals.csv"),
                          c("quarter", "quarter_end_date", "cointegrating_residual"))
  stopifnot(nrow(residuals) == 40L, !anyDuplicated(residuals$quarter))
  residuals <- residuals[match(quarters, residuals$quarter), ]
  stopifnot(identical(residuals$quarter, quarters), identical(residuals$quarter_end_date, china$quarter_end_date))
  u <- residuals$cointegrating_residual
  stopifnot(all(is.finite(u)))
  fitted_china <- log_china - u

  # Cross-check against the stored first-stage coefficients, without fitting.
  coefficients <- read_table(file.path(tables, "02_cointegrating_regression.csv"), c("term", "estimate"))
  get_coef <- function(term) {
    v <- coefficients$estimate[coefficients$term == term]
    stopifnot(length(v) == 1L, is.finite(v))
    v
  }
  seasonal_coef <- c(Q1 = 0, Q2 = get_coef("seasonQ2"), Q3 = get_coef("seasonQ3"), Q4 = get_coef("seasonQ4"))
  fitted_check <- get_coef("(Intercept)") + get_coef("log_ap_other") * log_ap + unname(seasonal_coef[seasons])
  stopifnot(max(abs(fitted_check - fitted_china)) < 1e-8)

  # Reconstruct the exact adjusted first differences used in script 23.
  profile <- read_table(file.path(tables, "09_bootstrap_seasonal_profile.csv"),
                        c("series", "season", "centered_seasonal_effect"))
  adjustment <- function(series) {
    x <- profile[profile$series == series, ]
    stopifnot(nrow(x) == 4L, !anyDuplicated(x$season), setequal(x$season, paste0("Q", 1:4)))
    v <- setNames(x$centered_seasonal_effect, x$season)
    stopifnot(all(is.finite(v)), abs(sum(v)) < 1e-8)
    unname(v[seasons])
  }
  d_china <- diff(log_china - adjustment("China"))
  d_ap <- diff(log_ap - adjustment("AP_Other"))
  stopifnot(length(d_china) == 39L, length(d_ap) == 39L, all(is.finite(d_china)), all(is.finite(d_ap)))

  # The original scatter includes a descriptive straight line. Compute its
  # slope/intercept directly from the displayed pairs (no lm call).
  stopifnot(stats::var(d_ap) > 0)
  scatter_slope <- stats::cov(d_ap, d_china) / stats::var(d_ap)
  scatter_intercept <- mean(d_china) - scatter_slope * mean(d_ap)

  export <- function(path, width, height, draw) {
    dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
    grDevices::png(path, width = width, height = height, units = "in", res = 300, bg = "white")
    on.exit(grDevices::dev.off(), add = TRUE)
    draw()
    message("[FIGURE] ", path)
    invisible(path)
  }

  # Script 22: identical quarterly levels and first differences.
  ts_series <- list(stats::ts(log_china, start = c(2015, 1), frequency = 4),
                    stats::ts(log_ap, start = c(2015, 1), frequency = 4),
                    stats::ts(log_ratio, start = c(2015, 1), frequency = 4))
  path22 <- file.path(figure_root, "integration22", "fig01_integration_inspection.png")
  export(path22, 9, 7.5, function() {
    graphics::par(mfrow = c(3, 2), mar = c(3.6, 4.2, 3, 1), cex.main = 0.9)
    series_names <- c("China", "Asia Pacific Other", "China / AP Other")
    for (i in seq_along(ts_series)) {
      x <- ts_series[[i]]
      label_level <- if (i == 3) tr("Log ratio", "Log. del cociente") else tr("Log sales", "Log. de ventas")
      label_diff <- if (i == 3) tr("Change in log ratio", "Variación log. del cociente") else tr("Change in log sales", "Variación log. de ventas")
      graphics::plot(x, main = paste(series_names[i], "–", label_level), ylab = label_level, xlab = tr("Year", "Año"))
      graphics::plot(diff(x), main = paste(series_names[i], "–", tr("First differences", "Primeras diferencias")), ylab = label_diff, xlab = tr("Year", "Año"))
      graphics::abline(h = 0, lty = 2)
    }
  })

  # Script 23: the original four diagnostic panels, reconstructed solely
  # from stored first-stage residuals and centered seasonal coefficients.
  # A descriptive scatter line and ACF are plotting arithmetic, not new tests.
  path23 <- file.path(figure_root, "integration23", "fig01_engle_granger_diagnostics.png")
  export(path23, 2000/220, 1500/220, function() {
    graphics::par(mfrow = c(2, 2), mar = c(4.5, 4.4, 3.2, 1), cex.main = 0.9)
    tt <- seq_along(quarters)
    ticks <- seq(1, length(tt), by = 4)
    quarter_axis <- function() graphics::axis(1, at = ticks, labels = quarters[ticks], las = 2, cex.axis = 0.7)
    graphics::plot(tt, log_china, type = "l", lwd = 2, xaxt = "n", xlab = tr("Quarter", "Trimestre"),
                   ylab = tr("Log sales", "Log. de ventas"), main = tr("China: observed and fitted", "China: valores observados y ajustados"))
    graphics::lines(tt, fitted_china, lty = 2, lwd = 2)
    quarter_axis()
    graphics::legend("topleft", legend = tr(c("Observed China", "Engle-Granger fitted"), c("China observada", "Ajuste de Engle–Granger")), lty = c(1, 2), lwd = 2, bty = "n", cex = 0.8)
    graphics::plot(tt, u, type = "l", lwd = 2, xaxt = "n", xlab = tr("Quarter", "Trimestre"), ylab = tr("Residual", "Residuo"),
                   main = tr("First-stage residuals", "Residuos de la primera etapa"))
    graphics::abline(h = 0, lty = 2)
    quarter_axis()
    a <- stats::acf(u, lag.max = 8, plot = FALSE)
    graphics::plot(a, main = tr("ACF: first-stage residuals", "ACF: residuos de la primera etapa"), xlab = tr("Lag", "Rezago"), ylab = tr("ACF", "ACF"))
    graphics::plot(d_ap, d_china, pch = 19, xlab = tr("AP Other adjusted log change", "Variación log. ajustada de AP Other"),
                   ylab = tr("China adjusted log change", "Variación log. ajustada de China"), main = tr("Paired quarterly changes", "Variaciones trimestrales emparejadas"))
    graphics::abline(a = scatter_intercept, b = scatter_slope, lty = 2)
  })
  message("[DONE] Phase 4 figures exported in ", language, ". No econometric tests or models re-estimated.")
  invisible(c(path22, path23))
}

local({
  language <- Sys.getenv("SEMICON_FIG_LANGUAGE", "es")
  stopifnot(language %in% c("en", "es", "both"))
  for (lang in if (language == "both") c("en", "es") else language) {
    run_script24(lang)
  }
})
