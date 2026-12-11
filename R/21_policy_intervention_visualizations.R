# Semiconductors II
# 21_policy_intervention_visualizations.R
# Phase 3C - Figures for the results report
#
# Reads the output tables of script 20 and draws the report figures.
# NO MODEL IS ESTIMATED HERE. Figures use stored outputs and simple arithmetic
# (model-implied growth rates in Figure 4; signed t statistics in Figure 6,
# recovered as sign(beta) * |t| from the stored date profile).
#
# Terminology used in all figures: "America" is the WSTS Americas region
# (shipment destination, not U.S. domestic sales); "Asia Pacific"; and
# "Asia Pacific Other" (AP Other) = Asia Pacific excluding China.
#
# Historical associations, NOT causal effects.

run_script21 <- function(language = c("en", "es")) {

  language <- match.arg(language)

  # ==========================================================
  # 1. CONFIGURATION
  # ==========================================================

  input_dir <- "output/tables/phase3/intervention20"
  output_dir <- if (language == "es") {
    "output/figures/informe_es/phase3/intervention21"
  } else {
    "output/figures/phase3/intervention21"
  }

  fig_dpi <- 300

  if (!requireNamespace("ggplot2", quietly = TRUE)) {
    stop("Install the ggplot2 package first.")
  }

  stopifnot(dir.exists(input_dir))

  dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

  # Consistent report palette; line types also distinguish scenarios.

  palette <- c(
    china = "#C8501E",
    ap = "#1F6FB2",
    dark = "#222222",
    america = "#2A9D6E",
    europe = "#B5679B",
    japan = "#D9A21B",
    pre = "#A9B4C0",
    post = "#1F3A5F",
    grey = "#7A7A7A"
  )

  clr <- function(key) unname(palette[key])

  # First Section 301 tariffs: 6 July 2018 = 2018Q3 = 2018.5 on a
  # year + (quarter - 1) / 4 time axis.

  event_time <- 2018.5

  # Localize presentation only; source keys and saved statistics remain unchanged.
  dictionary <- c(
    "Source: WSTS and SIA series harmonised in this project (script 20 outputs)." = "Fuente: series WSTS y SIA armonizadas en el proyecto (salidas del script 20).",
    "Historical associations, not causal effects." = "Asociaciones históricas, no efectos causales.",
    "First Section 301 tariffs\n(6 July 2018)" = "Primeros aranceles de la Sección 301\n(6 de julio de 2018)",
    "Global semiconductor market" = "Mercado mundial de semiconductores",
    "Annual worldwide sales, current USD billions" = "Ventas mundiales anuales, en miles de millones de USD corrientes",
    "Nominal values (WSTS); no adjustment for prices or product mix. The dashed line marks the event year." = "Valores nominales (WSTS), sin ajuste por precios ni composición de productos. La línea discontinua señala el año del evento.",
    "Regional reconfiguration of semiconductor sales" = "Redistribución regional de las ventas de semiconductores",
    "Shaded window 2021-2024: America %+.1f pp, Asia Pacific %+.1f pp of world sales" = "Período sombreado 2021-2024: Américas %+.1f pp, Asia Pacific %+.1f pp de las ventas mundiales",
    "Share of worldwide sales" = "Participación en las ventas mundiales",
    "WSTS regions are shipment destinations, not production locations." = "Las regiones de WSTS corresponden a destinos de envío, no a lugares de producción.",
    "America is the WSTS Americas region, not U.S. domestic sales." = "Américas es la región de WSTS, no las ventas internas de Estados Unidos.",
    "Relative expansion" = "Expansión relativa",
    "Stabilisation" = "Estabilización",
    "Relative weakening" = "Debilitamiento relativo",
    "First Section 301 tariffs\n(6 July 2018; event quarter 2018Q3)" = "Primeros aranceles de la Sección 301\n(6 de julio de 2018; trimestre 2018Q3)",
    "China's relative market position" = "Posición relativa de China",
    "China's share of annual sales within China + Asia Pacific Other" = "Participación anual de China dentro de China + Asia Pacific Other",
    "China's share" = "Participación de China",
    "Annual totals. Shaded phases are descriptive readings, not tested structural breaks." = "Totales anuales. Las etapas sombreadas son descriptivas, no quiebres estructurales confirmados.",
    "The hollow 2025 point is a first release with a different revision horizon." = "El punto hueco de 2025 corresponde a una primera publicación, con otro horizonte de revisión.",
    "Before 2018Q3" = "Antes de 2018Q3",
    "From 2018Q3" = "Desde 2018Q3",
    "A. Model-implied annual growth" = "A. Crecimiento anual implícito en el modelo",
    "all three intervals include zero" = "los tres intervalos incluyen el cero",
    "see the results report for intervals that exclude zero" = "véase el informe de resultados para los intervalos que excluyen el cero",
    "B. Change in annual growth factor (nominal 95% CI)" = "B. Cambio del factor anual (IC nominal del 95%)",
    "Where does the relative slowdown come from?" = "¿De dónde proviene la desaceleración relativa?",
    "Annual growth of sales shipped to China, to Asia Pacific Other (AP Other), and of their ratio" = "Crecimiento anual de las ventas destinadas a China y AP Other, y de su cociente",
    "Panel A: arithmetic on the stored coefficients of M0 and of the two component regressions, seasons equally weighted." = "Panel A: cálculos con los coeficientes guardados de M0 y sus dos componentes, con igual peso estacional.",
    "Panel B: nominal HAC(1) intervals; %s." = "Panel B: intervalos nominales HAC(1); %s.",
    "The decomposition is interpretive, not an additional family of confirmatory tests." = "La descomposición es interpretativa, no un conjunto adicional de pruebas confirmatorias.",
    "M0, HAC(1) - primary" = "M0, HAC(1) - principal",
    "M0, classical errors" = "M0, errores clásicos",
    "M0, HC3 errors" = "M0, errores HC3",
    "M0, HAC(4) errors" = "M0, errores HAC(4)",
    "M0 from 2018Q4" = "M0 desde 2018Q4",
    "M0 with COVID indicator" = "M0 con indicador COVID",
    "M0 extended to 2025 (mixed vintage)" = "M0 extendido a 2025 (distinta revisión)",
    "Exploratory: 2022Q4, descriptive interval" = "Exploratorio: 2022Q4, intervalo descriptivo",
    "M1, classical errors" = "M1, errores clásicos",
    "M1, HC3 errors" = "M1, errores HC3",
    "M1, HAC(4) errors" = "M1, errores HAC(4)",
    "A. M0: change in annual growth of the ratio (%)" = "A. M0: cambio del factor de crecimiento anual (%)",
    "B. M1: total permanent level shift of the ratio (%)" = "B. M1: desplazamiento permanente total del cociente (%)",
    "Primary" = "Principal",
    "Sensitivity" = "Sensibilidad",
    "Secondary" = "Secundario",
    "Exploratory" = "Exploratorio",
    "nominal, no test" = "nominal, sin prueba",
    "Intervention estimates and robustness" = "Estimaciones de intervención y robustez",
    "Point estimate and nominal 95% interval; p-values are nominal" = "Estimación puntual e intervalo nominal del 95%; p-valores nominales",
    "Order follows the protocol, not the p-values. Panels use different units and scales." = "El orden sigue el protocolo, no los p-valores. Los paneles representan magnitudes distintas y usan escalas propias.",
    "HAC(4) gives a smaller SE here; its finite-sample size was not calibrated." = "HAC(4) produce aquí un error estándar menor; no se calibró su tamaño en muestras pequeñas.",
    "The 2022Q4 row is exploratory: its interval is descriptive and nominal, and no test is reported." = "La fila de 2022Q4 es exploratoria: el intervalo es descriptivo y nominal; no se informa una prueba.",
    "%s (event date)\n|t| = %.2f" = "%s (evento)\n|t| = %.2f",
    "Largest |t| (uncalibrated): %s\n|t| = %.2f" = "Mayor |t| (sin calibrar): %s\n|t| = %.2f",
    "Sensitivity to the intervention date (exploratory)" = "Sensibilidad a la fecha de intervención (exploratoria)",
    "Signed HAC(1) t of the M0 step coefficient; %d of %d dates have negative coefficients" = "Estadístico t con signo (HAC(1), M0); %d de %d fechas tienen coeficientes negativos",
    "First quarter treated as post-event" = "Primer trimestre del período posterior al evento",
    "t statistic" = "Estadístico t",
    "Descriptive break-date scan, not a placebo test. The distribution of the largest |t| over" = "Búsqueda descriptiva de fechas de quiebre, no prueba placebo. No se calibró la distribución",
    "candidate dates was not calibrated, so no critical value is shown and the maximum has no" = "del mayor |t| entre fechas candidatas; por ello no se muestra un valor crítico ni se atribuye",
    "statistical interpretation. Candidate splits overlap and are not independent." = "al máximo una interpretación inferencial. Los cortes se superponen y no son independientes.",
    "Observed" = "Observada",
    "M0 fitted (D = 1)" = "M0 ajustada (D = 1)",
    "Pre-event seasonal extrapolation" = "Extrapolación estacional previa",
    "M0 reference (D = 0)" = "Referencia M0 (D = 0)",
    "Zero relative growth" = "Crecimiento relativo nulo",
    "Illustrative market-share trajectories" = "Trayectorias ilustrativas de participación",
    "China's quarterly share within China + Asia Pacific Other, anchored at 2018Q2" = "Participación trimestral de China dentro de China + Asia Pacific Other, desde 2018Q2",
    "Point-estimate illustrations; no uncertainty bands are shown. None is a causal counterfactual." = "Ilustraciones basadas en estimaciones puntuales, sin bandas de incertidumbre. Ninguna es un contrafactual causal.",
    "The M0 fitted path ends at the observed share by construction: because D is a regressor," = "La trayectoria ajustada de M0 termina en la participación observada por construcción: como D es un regresor,",
    "OLS residuals sum to zero over the 26 post-event quarters, so cumulated fitted and observed" = "los residuos de MCO suman cero en los 26 trimestres posteriores; las variaciones acumuladas ajustadas",
    "changes coincide at 2024Q4. This is an algebraic property, not evidence of fit." = "y observadas coinciden en 2024Q4. Es una propiedad algebraica, no evidencia de capacidad predictiva.",
    "Projecting growth estimated on 13 pre-event quarters over 26 quarters has limited economic plausibility" = "Prolongar durante 26 trimestres el crecimiento estimado con 13 cambios previos tiene plausibilidad económica limitada",
    "as a forecast; the logistic transformation only keeps shares between 0% and 100%." = "como pronóstico; la transformación logística solo mantiene las participaciones entre 0% y 100%.",
    "Illustrative market shares at 2024Q4" = "Participaciones ilustrativas en 2024Q4",
    "China's share within China + Asia Pacific Other" = "Participación de China dentro de China + Asia Pacific Other",
    "M0 fitted: %.2f%%, equal to the observed share by OLS construction (see Figure 7a);" = "M0 ajustada: %.2f%%, igual a la observada por construcción de MCO (figura 7a);",
    "fitted minus M0 reference: %+.2f pp." = "ajustada menos referencia M0: %+.2f pp.",
    "Point estimates only; not identified causal counterfactuals." = "Solo estimaciones puntuales; no son contrafactuales causales identificados."
  )
  tr <- function(x) {
    if (language == "en") return(x)
    hit <- match(x, names(dictionary))
    ok <- !is.na(hit)
    x[ok] <- unname(dictionary[hit[ok]])
    x
  }
  tr_names <- function(x) {
    names(x) <- tr(names(x))
    x
  }
  region_labels <- function(x) {
    if (language == "en") return(x)
    labels <- c(America = "Américas", "Asia Pacific" = "Asia Pacific",
                Europe = "Europa", Japan = "Japón")
    unname(labels[x])
  }
  number_text <- function(x) {
    if (language == "en") return(as.character(x))
    format(x, trim = TRUE, scientific = FALSE, decimal.mark = ",")
  }
  # Localize formatted decimals, without changing numeric inputs.
  sprintf <- function(fmt, ...) {
    value <- base::sprintf(fmt, ...)
    if (language == "es") {
      value <- gsub("(?<=[0-9])\\.(?=[0-9])", ",", value, perl = TRUE)
    }
    value
  }

  source_note <- paste(
    tr("Source: WSTS and SIA series harmonised in this project (script 20 outputs)."),
    tr("Historical associations, not causal effects.")
  )

  make_caption <- function(extra = NULL) {
    paste(unlist(lapply(c(extra, source_note), strwrap, width = 100)),
          collapse = "\n")
  }

  pct_axis <- function(x) paste0(number_text(x), "%")

  theme_report <- function() {
    ggplot2::theme_minimal(base_size = 11) +
      ggplot2::theme(
        plot.title = ggplot2::element_text(face = "bold", size = 13),
        plot.subtitle = ggplot2::element_text(colour = "#444444"),
        plot.caption = ggplot2::element_text(
          colour = "#666666", size = 8, hjust = 0
        ),
        plot.caption.position = "plot",
        panel.grid.minor = ggplot2::element_blank(),
        legend.position = "bottom",
        strip.text = ggplot2::element_text(face = "bold", hjust = 0)
      )
  }

  read_table <- function(name, required = NULL) {

    path <- file.path(input_dir, name)

    if (!file.exists(path)) {
      stop("Missing input: ", path, ". Run script 20 first.")
    }

    x <- read.csv(path, stringsAsFactors = FALSE)

    if (!is.null(required)) {

      missing_cols <- setdiff(required, names(x))

      if (length(missing_cols) > 0) {
        stop(
          name, " is missing columns: ",
          paste(missing_cols, collapse = ", "),
          "\nAvailable columns: ",
          paste(names(x), collapse = ", ")
        )
      }
    }

    x
  }

  save_figure <- function(plot, filename, width = 8, height = 5) {

    path <- file.path(output_dir, filename)

    ggplot2::ggsave(
      filename = path,
      plot = plot,
      width = width,
      height = height,
      dpi = fig_dpi,
      bg = "white"
    )

    cat("[FIGURE]", path, "\n")
  }

  quarter_to_time <- function(q) {

    ok <- grepl("^[0-9]{4}Q[1-4]$", q)

    if (!all(ok)) {
      stop(
        "Unexpected quarter format: ",
        paste(head(q[!ok], 3), collapse = ", ")
      )
    }

    as.numeric(substr(q, 1, 4)) +
      (as.numeric(substr(q, 6, 6)) - 1) / 4
  }

  cat("[LOAD] Script 20 tables from", input_dir, "\n")

  # ==========================================================
  # 2. FIGURE 1 - GLOBAL SEMICONDUCTOR MARKET
  # ==========================================================

  world <- read_table(
    "01_world_regional_context.csv",
    c("year", "series", "sales_usd_billions", "world_share_pct")
  )

  w <- world[world$series == "Worldwide", ]
  w <- w[order(w$year), ]

  w_labels <- w[w$year %in% c(2018, max(w$year)), ]
  w_2018 <- w$sales_usd_billions[w$year == 2018]

  fig1 <- ggplot2::ggplot(
    w,
    ggplot2::aes(x = year, y = sales_usd_billions)
  ) +
    ggplot2::geom_col(
      fill = clr("dark"),
      width = 0.7
    ) +
    # The event marker starts above the 2018 value label to avoid overlap.
    ggplot2::annotate(
      "segment",
      x = 2018, xend = 2018,
      y = w_2018 * 1.08, yend = max(w$sales_usd_billions) * 1.05,
      linetype = "dashed",
      colour = clr("china")
    ) +
    ggplot2::annotate(
      "text",
      x = 2017.8,
      y = max(w$sales_usd_billions) * 0.95,
      label = tr("First Section 301 tariffs\n(6 July 2018)"),
      hjust = 1,
      size = 3.2,
      colour = clr("china")
    ) +
    ggplot2::geom_text(
      data = w_labels,
      ggplot2::aes(label = sprintf("%.0f", sales_usd_billions)),
      vjust = -0.5,
      size = 3.2
    ) +
    ggplot2::scale_x_continuous(breaks = w$year) +
    ggplot2::scale_y_continuous(
      labels = function(x) if (language == "es") number_text(x) else paste0("$", x, "B"),
      expand = ggplot2::expansion(mult = c(0, 0.08))
    ) +
    ggplot2::labs(
      title = tr("Global semiconductor market"),
      subtitle = tr("Annual worldwide sales, current USD billions"),
      x = NULL,
      y = NULL,
      caption = make_caption(
        tr("Nominal values (WSTS); no adjustment for prices or product mix. The dashed line marks the event year.")
      )
    ) +
    theme_report() +
    ggplot2::theme(axis.text.x = ggplot2::element_text(size = 8.5))

  save_figure(fig1, "fig01_global_market.png")

  # ==========================================================
  # 3. FIGURE 2 - REGIONAL RECONFIGURATION
  # ==========================================================

  regions <- c("America", "Asia Pacific", "Europe", "Japan")

  r <- world[world$series %in% regions, ]

  r$series <- factor(
    r$series,
    levels = regions,
    labels = c("America", "Asia Pacific", "Europe", "Japan")
  )

  region_colours <- c(
    "America" = clr("america"),
    "Asia Pacific" = clr("ap"),
    "Europe" = clr("europe"),
    "Japan" = clr("japan")
  )

  share_change <- function(s) {
    r$world_share_pct[r$series == s & r$year == 2024] -
      r$world_share_pct[r$series == s & r$year == 2021]
  }

  fig2 <- ggplot2::ggplot(
    r,
    ggplot2::aes(
      x = year,
      y = world_share_pct,
      colour = series
    )
  ) +
    ggplot2::annotate(
      "rect",
      xmin = 2021, xmax = 2024,
      ymin = -Inf, ymax = Inf,
      alpha = 0.07, fill = clr("grey")
    ) +
    ggplot2::annotate(
      "text",
      x = 2022.5, y = 3,
      label = "2021-2024",
      size = 3,
      colour = "#555555"
    ) +
    ggplot2::geom_line(linewidth = 1) +
    ggplot2::geom_point(size = 1.6) +
    ggplot2::scale_colour_manual(values = region_colours, name = NULL,
                                 labels = region_labels) +
    ggplot2::scale_x_continuous(breaks = sort(unique(r$year))) +
    ggplot2::scale_y_continuous(
      labels = pct_axis,
      limits = c(0, NA)
    ) +
    ggplot2::labs(
      title = tr("Regional reconfiguration of semiconductor sales"),
      subtitle = sprintf(
        tr("Shaded window 2021-2024: America %+.1f pp, Asia Pacific %+.1f pp of world sales"),
        share_change("America"),
        share_change("Asia Pacific")
      ),
      x = NULL,
      y = tr("Share of worldwide sales"),
      caption = make_caption(paste(
        tr("WSTS regions are shipment destinations, not production locations."),
        tr("America is the WSTS Americas region, not U.S. domestic sales.")
      ))
    ) +
    theme_report() +
    ggplot2::theme(axis.text.x = ggplot2::element_text(size = 8.5))

  save_figure(fig2, "fig02_regional_shares.png")

  # ==========================================================
  # 4. FIGURE 3 - CHINA'S RELATIVE POSITION
  # ==========================================================

  cn <- read_table(
    "02_china_annual_context.csv",
    c("year", "vintage", "china_share_pct")
  )

  cn <- cn[order(cn$year), ]

  cn_main <- cn[cn$vintage == "plus_12_months", ]
  cn_last <- cn[cn$vintage != "plus_12_months", ]

  cn_bridge <- rbind(
    cn_main[nrow(cn_main), c("year", "china_share_pct")],
    cn_last[, c("year", "china_share_pct")]
  )

  phases <- data.frame(
    xmin = c(2015, 2018, 2021),
    xmax = c(2018, 2021, 2024),
    label = c(
      tr("Relative expansion"),
      tr("Stabilisation"),
      tr("Relative weakening")
    ),
    stringsAsFactors = FALSE
  )

  phase_colours <- tr_names(c(
    "Relative expansion" = clr("ap"),
    "Stabilisation" = clr("grey"),
    "Relative weakening" = clr("china")
  ))

  cn_labels <- cn[cn$year %in% c(2015, 2018, 2021, 2024, max(cn$year)), ]
  # Keep labels off the event line (2018) and the dotted 2025 bridge.
  cn_labels$hj <- ifelse(cn_labels$year == 2018, 1.1, 0.5)
  cn_labels$vj <- ifelse(cn_labels$vintage != "plus_12_months", 2, -1)

  fig3 <- ggplot2::ggplot() +
    ggplot2::geom_rect(
      data = phases,
      ggplot2::aes(
        xmin = xmin, xmax = xmax,
        ymin = -Inf, ymax = Inf,
        fill = label
      ),
      alpha = 0.12
    ) +
    ggplot2::scale_fill_manual(values = phase_colours, guide = "none") +
    ggplot2::geom_text(
      data = phases,
      ggplot2::aes(x = (xmin + xmax) / 2, y = 59.4, label = label),
      size = 3.2,
      colour = "#333333"
    ) +
    ggplot2::geom_vline(
      xintercept = 2018,
      linetype = "dashed",
      colour = clr("dark")
    ) +
    ggplot2::annotate(
      "text",
      x = 2018.1,
      y = 45.6,
      label = tr("First Section 301 tariffs\n(6 July 2018; event quarter 2018Q3)"),
      hjust = 0,
      size = 3,
      colour = clr("dark")
    ) +
    ggplot2::geom_line(
      data = cn_bridge,
      ggplot2::aes(x = year, y = china_share_pct),
      linetype = "dotted",
      colour = clr("china"),
      linewidth = 0.9
    ) +
    ggplot2::geom_line(
      data = cn_main,
      ggplot2::aes(x = year, y = china_share_pct),
      colour = clr("china"),
      linewidth = 1.1
    ) +
    ggplot2::geom_point(
      data = cn_main,
      ggplot2::aes(x = year, y = china_share_pct),
      colour = clr("china"),
      size = 2.2
    ) +
    ggplot2::geom_point(
      data = cn_last,
      ggplot2::aes(x = year, y = china_share_pct),
      colour = clr("china"),
      fill = "white",
      shape = 21,
      size = 2.6,
      stroke = 1
    ) +
    ggplot2::geom_text(
      data = cn_labels,
      ggplot2::aes(
        x = year, y = china_share_pct,
        label = sprintf("%.1f%%", china_share_pct),
        hjust = hj, vjust = vj
      ),
      size = 3
    ) +
    ggplot2::scale_x_continuous(breaks = cn$year) +
    ggplot2::scale_y_continuous(
      labels = pct_axis
    ) +
    ggplot2::coord_cartesian(ylim = c(45, 60)) +
    ggplot2::labs(
      title = tr("China's relative market position"),
      subtitle = tr("China's share of annual sales within China + Asia Pacific Other"),
      x = NULL,
      y = tr("China's share"),
      caption = make_caption(paste(
        tr("Annual totals. Shaded phases are descriptive readings, not tested structural breaks."),
        tr("The hollow 2025 point is a first release with a different revision horizon.")
      ))
    ) +
    theme_report()

  save_figure(fig3, "fig03_china_relative_position.png")

  # ==========================================================
  # 5. FIGURE 4 - GROWTH DECOMPOSITION
  # ==========================================================

  # Arithmetic on stored coefficients, no estimation:
  # pre-event quarterly growth = intercept + mean of the four seasonal
  # effects (Q1 = 0); post-event adds the D coefficient; annualised as
  # 100 * expm1(4 * quarterly log growth).

  coefs <- read_table(
    "13_model_coefficients.csv",
    c("model", "term", "estimate")
  )

  growth_from <- function(model) {

    d <- coefs[coefs$model == model, ]

    coef_of <- function(term) {

      v <- d$estimate[d$term == term]

      if (length(v) != 1) {
        stop("Coefficient not found: ", model, " / ", term)
      }

      v
    }

    pre_q <- coef_of("(Intercept)") +
      mean(c(0, coef_of("season2"), coef_of("season3"), coef_of("season4")))

    post_q <- pre_q + coef_of("D")

    c(
      pre = 100 * expm1(4 * pre_q),
      post = 100 * expm1(4 * post_q)
    )
  }

  series_def <- data.frame(
    series = c("China", "Asia Pacific\nOther", "China /\nAP Other"),
    model = c("China", "AP_Other", "M0"),
    stringsAsFactors = FALSE
  )

  panel_a <- do.call(
    rbind,
    lapply(seq_len(nrow(series_def)), function(i) {

      g <- growth_from(series_def$model[i])

      data.frame(
        series = series_def$series[i],
        period = c(tr("Before 2018Q3"), tr("From 2018Q3")),
        value = unname(c(g["pre"], g["post"])),
        stringsAsFactors = FALSE
      )
    })
  )

  panel_a$series <- factor(panel_a$series, levels = series_def$series)
  panel_a$period <- factor(
    panel_a$period,
    levels = c(tr("Before 2018Q3"), tr("From 2018Q3"))
  )
  panel_a$vj <- ifelse(panel_a$value >= 0, -0.4, 1.3)
  panel_a$panel <- tr("A. Model-implied annual growth")

  dec <- read_table(
    "06_growth_decomposition.csv",
    c(
      "model", "inference", "economic_change_pct",
      "economic_ci_lower_pct", "economic_ci_upper_pct"
    )
  )

  dec_row <- function(model) {

    d <- dec[dec$model == model & dec$inference == "HAC1", ]

    if (nrow(d) != 1) {
      stop(
        "Expected one HAC1 row for ", model,
        " in 06_growth_decomposition.csv.\nModels available: ",
        paste(unique(dec$model), collapse = ", ")
      )
    }

    d
  }

  dec_models <- c(
    "China_absolute_sales",
    "AP_Other_absolute_sales",
    "M0_2018Q3"
  )

  panel_b <- do.call(
    rbind,
    lapply(seq_along(dec_models), function(i) {

      d <- dec_row(dec_models[i])

      data.frame(
        series = series_def$series[i],
        est = d$economic_change_pct,
        lo = d$economic_ci_lower_pct,
        hi = d$economic_ci_upper_pct,
        stringsAsFactors = FALSE
      )
    })
  )

  panel_b$series <- factor(panel_b$series, levels = series_def$series)
  zero_note <- if (all(panel_b$lo < 0 & panel_b$hi > 0)) {
    tr("all three intervals include zero")
  } else {
    tr("see the results report for intervals that exclude zero")
  }
  panel_b$panel <- tr("B. Change in annual growth factor (nominal 95% CI)")

  panel_levels <- c(
    tr("A. Model-implied annual growth"),
    tr("B. Change in annual growth factor (nominal 95% CI)")
  )

  panel_a$panel <- factor(panel_a$panel, levels = panel_levels)
  panel_b$panel <- factor(panel_b$panel, levels = panel_levels)

  fig4 <- ggplot2::ggplot() +
    ggplot2::geom_hline(yintercept = 0, colour = "#777777") +
    ggplot2::geom_col(
      data = panel_a,
      ggplot2::aes(x = series, y = value, fill = period),
      position = ggplot2::position_dodge(width = 0.7),
      width = 0.6
    ) +
    ggplot2::geom_text(
      data = panel_a,
      ggplot2::aes(
        x = series, y = value, group = period,
        label = sprintf("%+.1f%%", value),
        vjust = vj
      ),
      position = ggplot2::position_dodge(width = 0.7),
      size = 3
    ) +
    ggplot2::geom_pointrange(
      data = panel_b,
      ggplot2::aes(x = series, y = est, ymin = lo, ymax = hi),
      colour = clr("dark")
    ) +
    ggplot2::scale_fill_manual(
      values = tr_names(c(
        "Before 2018Q3" = clr("pre"),
        "From 2018Q3" = clr("post")
      )),
      name = NULL
    ) +
    ggplot2::scale_y_continuous(labels = pct_axis) +
    ggplot2::facet_wrap(~panel, scales = "free_y") +
    ggplot2::labs(
      title = tr("Where does the relative slowdown come from?"),
      subtitle = tr("Annual growth of sales shipped to China, to Asia Pacific Other (AP Other), and of their ratio"),
      x = NULL,
      y = NULL,
      caption = make_caption(paste(
        tr("Panel A: arithmetic on the stored coefficients of M0 and of the two component regressions, seasons equally weighted."),
        sprintf(tr("Panel B: nominal HAC(1) intervals; %s."), zero_note),
        tr("The decomposition is interpretive, not an additional family of confirmatory tests.")
      ))
    ) +
    theme_report() +
    ggplot2::theme(axis.text.x = ggplot2::element_text(size = 8.5))

  save_figure(fig4, "fig04_growth_decomposition.png", width = 10, height = 5.2)

  # ==========================================================
  # 6. FIGURE 5 - INTERVENTION ESTIMATES AND ROBUSTNESS
  # ==========================================================

  res <- read_table(
    "07_intervention_results.csv",
    c(
      "model", "inference", "p_value", "economic_change_pct",
      "economic_ci_lower_pct", "economic_ci_upper_pct"
    )
  )

  # Order follows the protocol (not the p-values).

  spec <- data.frame(
    model = c(
      "M0_2018Q3", "M0_2018Q3", "M0_2018Q3", "M0_2018Q3",
      "M0_2018Q4", "M0_COVID_block", "M0_extension_2025_mixed_boundary",
      "exploratory_2022Q4",
      "M1_permanent_level_shift", "M1_permanent_level_shift",
      "M1_permanent_level_shift", "M1_permanent_level_shift"
    ),
    inference = c(
      "HAC1", "classical", "HC3", "HAC4",
      "HAC1", "HAC1", "HAC1",
      "HAC1",
      "HAC1", "classical", "HC3", "HAC4"
    ),
    label = c(
      tr("M0, HAC(1) - primary"), tr("M0, classical errors"),
      tr("M0, HC3 errors"), tr("M0, HAC(4) errors"),
      tr("M0 from 2018Q4"), tr("M0 with COVID indicator"),
      tr("M0 extended to 2025 (mixed vintage)"),
      tr("Exploratory: 2022Q4, descriptive interval"),
      "M1, HAC(1)", tr("M1, classical errors"),
      tr("M1, HC3 errors"), tr("M1, HAC(4) errors")
    ),
    panel = c(
      rep(tr("A. M0: change in annual growth of the ratio (%)"), 8),
      rep(tr("B. M1: total permanent level shift of the ratio (%)"), 4)
    ),
    kind = c(
      tr("Primary"), rep(tr("Sensitivity"), 6), tr("Exploratory"),
      rep(tr("Secondary"), 4)
    ),
    stringsAsFactors = FALSE
  )

  pick <- function(model, inference) {

    d <- res[res$model == model & res$inference == inference, ]

    if (nrow(d) != 1) {
      stop(
        "Expected exactly one row for ", model, " / ", inference,
        " in 07_intervention_results.csv.\nModels available: ",
        paste(unique(res$model), collapse = ", ")
      )
    }

    d
  }

  plot5 <- do.call(
    rbind,
    lapply(seq_len(nrow(spec)), function(i) {

      d <- pick(spec$model[i], spec$inference[i])

      p_text <- if (is.na(d$p_value)) {
        tr("nominal, no test")
      } else {
        sprintf("p = %.3f", d$p_value)
      }

      data.frame(
        label = paste0(spec$label[i], "  (", p_text, ")"),
        panel = spec$panel[i],
        kind = spec$kind[i],
        est = d$economic_change_pct,
        lo = d$economic_ci_lower_pct,
        hi = d$economic_ci_upper_pct,
        stringsAsFactors = FALSE
      )
    })
  )

  plot5$panel <- factor(plot5$panel, levels = unique(spec$panel))
  kind_levels <- c(tr("Primary"), tr("Sensitivity"), tr("Secondary"), tr("Exploratory"))
  plot5$kind <- factor(plot5$kind, levels = kind_levels)
  plot5$label <- factor(plot5$label, levels = rev(plot5$label))

  fig5 <- ggplot2::ggplot(
    plot5,
    ggplot2::aes(x = est, y = label, colour = kind)
  ) +
    ggplot2::geom_vline(
      xintercept = 0,
      linetype = "dashed",
      colour = "#777777"
    ) +
    ggplot2::geom_pointrange(
      ggplot2::aes(xmin = lo, xmax = hi, linetype = kind)
    ) +
    ggplot2::scale_colour_manual(
      values = tr_names(c(
        "Primary" = clr("dark"),
        "Sensitivity" = clr("ap"),
        "Secondary" = clr("europe"),
        "Exploratory" = clr("grey")
      )),
      breaks = kind_levels,
      name = NULL
    ) +
    ggplot2::scale_linetype_manual(
      values = tr_names(c(
        "Primary" = "solid",
        "Sensitivity" = "solid",
        "Secondary" = "solid",
        "Exploratory" = "dashed"
      )),
      breaks = kind_levels,
      name = NULL
    ) +
    ggplot2::scale_x_continuous(labels = pct_axis) +
    # Panels measure different estimands, so each keeps its own x scale.
    ggplot2::facet_wrap(~panel, ncol = 1, scales = "free") +
    ggplot2::labs(
      title = tr("Intervention estimates and robustness"),
      subtitle = tr("Point estimate and nominal 95% interval; p-values are nominal"),
      x = NULL,
      y = NULL,
      caption = make_caption(paste(
        tr("Order follows the protocol, not the p-values. Panels use different units and scales."),
        tr("HAC(4) gives a smaller SE here; its finite-sample size was not calibrated."),
        tr("The 2022Q4 row is exploratory: its interval is descriptive and nominal, and no test is reported.")
      ))
    ) +
    theme_report()

  save_figure(fig5, "fig05_intervention_estimates.png", width = 9, height = 8)

  # ==========================================================
  # 7. FIGURE 6 - BREAK-DATE SENSITIVITY
  # ==========================================================

  scan <- read_table(
    "08_date_sensitivity_profile.csv",
    c("quarter", "beta", "abs_t", "actual_event")
  )

  scan$actual_event <- as.logical(scan$actual_event)
  scan <- scan[order(quarter_to_time(scan$quarter)), ]
  scan$quarter <- factor(scan$quarter, levels = scan$quarter)

  # Signed t recovered from stored outputs: t = beta / SE with SE > 0,
  # so sign(t) = sign(beta). No model is re-estimated.
  scan$t_signed <- sign(scan$beta) * scan$abs_t

  # Highlighted points are identified by |t|, as in the results report.
  peak <- scan[which.max(scan$abs_t), ]
  event <- scan[scan$actual_event, ]
  stopifnot(nrow(event) == 1L)
  n_negative <- sum(scan$beta < 0)

  fig6 <- ggplot2::ggplot(
    scan,
    ggplot2::aes(x = quarter, y = t_signed, group = 1)
  ) +
    ggplot2::geom_hline(yintercept = 0, colour = "#777777") +
    ggplot2::geom_line(colour = clr("grey")) +
    ggplot2::geom_point(colour = clr("grey"), size = 2) +
    ggplot2::geom_point(
      data = event,
      colour = clr("china"),
      size = 3.8
    ) +
    ggplot2::geom_point(
      data = peak,
      colour = clr("ap"),
      size = 3.8,
      shape = 17
    ) +
    ggplot2::geom_text(
      data = event,
      ggplot2::aes(label = sprintf(tr("%s (event date)\n|t| = %.2f"),
                                   quarter, abs_t)),
      colour = clr("china"),
      hjust = 1,
      nudge_x = -0.35,
      size = 3.1,
      lineheight = 0.9
    ) +
    ggplot2::geom_text(
      data = peak,
      ggplot2::aes(label = sprintf(tr("Largest |t| (uncalibrated): %s\n|t| = %.2f"),
                                   quarter, abs_t)),
      colour = clr("ap"),
      hjust = 0,
      nudge_x = 0.35,
      size = 3.1,
      lineheight = 0.9
    ) +
    ggplot2::scale_y_continuous(
      expand = ggplot2::expansion(mult = c(0.15, 0.15))
    ) +
    ggplot2::labs(
      title = tr("Sensitivity to the intervention date (exploratory)"),
      subtitle = sprintf(
        tr("Signed HAC(1) t of the M0 step coefficient; %d of %d dates have negative coefficients"),
        n_negative, nrow(scan)
      ),
      x = tr("First quarter treated as post-event"),
      y = tr("t statistic"),
      caption = make_caption(paste(
        tr("Descriptive break-date scan, not a placebo test. The distribution of the largest |t| over"),
        tr("candidate dates was not calibrated, so no critical value is shown and the maximum has no"),
        tr("statistical interpretation. Candidate splits overlap and are not independent.")
      ))
    ) +
    theme_report() +
    ggplot2::theme(
      axis.text.x = ggplot2::element_text(angle = 45, hjust = 1)
    )

  save_figure(fig6, "fig06_date_sensitivity.png")

  # ==========================================================
  # 8. FIGURE 7 - ILLUSTRATIVE SCENARIOS
  # ==========================================================

  # Script 20 writes five explicitly named series in percentage units.
  # Do not merge the M0 fitted trajectory with its D = 0 reference.
  path_labels <- c(
    observed_share_pct = tr("Observed"),
    m0_fitted_share_pct = tr("M0 fitted (D = 1)"),
    pre_only_share_pct = tr("Pre-event seasonal extrapolation"),
    m0_reference_share_pct = tr("M0 reference (D = 0)"),
    zero_growth_share_pct = tr("Zero relative growth")
  )

  scenario_colours <- tr_names(c(
    "Observed" = clr("dark"),
    "M0 fitted (D = 1)" = clr("america"),
    "Pre-event seasonal extrapolation" = clr("china"),
    "M0 reference (D = 0)" = clr("ap"),
    "Zero relative growth" = clr("grey")
  ))

  scenario_lines <- tr_names(c(
    "Observed" = "solid",
    "M0 fitted (D = 1)" = "dotdash",
    "Pre-event seasonal extrapolation" = "dashed",
    "M0 reference (D = 0)" = "longdash",
    "Zero relative growth" = "dotted"
  ))

  paths_raw <- read_table(
    "10_illustrative_share_paths.csv",
    c("quarter", names(path_labels))
  )
  scen <- read_table(
    "11_economic_scenarios.csv",
    c("scenario", "final_share_pct", "difference_vs_observed_pp")
  )
  m12 <- read_table(
    "12_m0_share_translation.csv",
    c("reference_share_pct", "fitted_share_pct", "implied_difference_pp")
  )

  scenario_value <- function(key) {
    v <- scen$final_share_pct[scen$scenario == key]
    stopifnot(length(v) == 1, is.finite(v))
    v
  }

  initial_share <- scenario_value("zero_relative_growth")
  observed_final <- scenario_value("observed")
  pre_final <- scenario_value("pre_only_seasonal_extrapolation")

  # All five paths start from the observed 2018Q2 share.
  paths_raw <- paths_raw[order(quarter_to_time(paths_raw$quarter)), ]
  stopifnot(
    nrow(paths_raw) == 26L,
    !anyDuplicated(paths_raw$quarter),
    all(quarter_to_time(paths_raw$quarter) == seq(2018.5, 2024.75, by = 0.25)),
    nrow(m12) == 1L
  )
  expected_final <- c(
    observed_share_pct = observed_final,
    m0_fitted_share_pct = m12$fitted_share_pct,
    pre_only_share_pct = pre_final,
    m0_reference_share_pct = m12$reference_share_pct,
    zero_growth_share_pct = initial_share
  )
  actual_final <- unlist(tail(paths_raw[names(path_labels)], 1), use.names = TRUE)
  stopifnot(
    all(is.finite(expected_final)),
    all(abs(actual_final[names(expected_final)] - expected_final) < 1e-6),
    abs(m12$fitted_share_pct - m12$reference_share_pct -
          m12$implied_difference_pp) < 1e-6
  )

  paths <- do.call(rbind, lapply(names(path_labels), function(col) {
    share <- paths_raw[[col]]
    stopifnot(is.numeric(share), all(is.finite(share)),
              all(share >= 0 & share <= 100))
    data.frame(
      quarter = c("2018Q2", paths_raw$quarter),
      scenario = unname(path_labels[col]),
      share = c(initial_share, share),
      stringsAsFactors = FALSE
    )
  }))
  paths$time <- quarter_to_time(paths$quarter)
  paths$scenario <- factor(paths$scenario, levels = unname(path_labels))

  fig7a <- ggplot2::ggplot(
    paths,
    ggplot2::aes(x = time, y = share, colour = scenario, linetype = scenario)
  ) +
    ggplot2::geom_vline(xintercept = event_time, colour = "#999999",
                        linetype = "dashed") +
    ggplot2::geom_line(linewidth = 0.95) +
    ggplot2::scale_colour_manual(values = scenario_colours, name = NULL) +
    ggplot2::scale_linetype_manual(values = scenario_lines, name = NULL) +
    ggplot2::scale_x_continuous(breaks = 2018:2024) +
    ggplot2::scale_y_continuous(labels = pct_axis) +
    ggplot2::labs(
      title = tr("Illustrative market-share trajectories"),
      subtitle = tr("China's quarterly share within China + Asia Pacific Other, anchored at 2018Q2"),
      x = NULL,
      y = tr("China's share"),
      caption = make_caption(c(
        paste(
          tr("Point-estimate illustrations; no uncertainty bands are shown. None is a causal counterfactual."),
          tr("The M0 fitted path ends at the observed share by construction: because D is a regressor,"),
          tr("OLS residuals sum to zero over the 26 post-event quarters, so cumulated fitted and observed"),
          tr("changes coincide at 2024Q4. This is an algebraic property, not evidence of fit.")
        ),
        paste(
          tr("Projecting growth estimated on 13 pre-event quarters over 26 quarters has limited economic plausibility"),
          tr("as a forecast; the logistic transformation only keeps shares between 0% and 100%.")
        )
      ))
    ) +
    theme_report() +
    ggplot2::guides(
      colour = ggplot2::guide_legend(nrow = 2),
      linetype = ggplot2::guide_legend(nrow = 2)
    )

  save_figure(fig7a, "fig07a_scenario_paths.png", width = 9, height = 6)

  # 7b. The four reference/observed endpoints.
  # M0 fitted is plotted separately in 7a; its endpoint is also reported
  # in the caption here, rather than assuming it equals the observed share.
  final_shares <- data.frame(
    scenario = unname(path_labels[c("observed_share_pct",
                                    "zero_growth_share_pct",
                                    "m0_reference_share_pct",
                                    "pre_only_share_pct")]),
    share = c(observed_final, initial_share,
              m12$reference_share_pct, pre_final),
    stringsAsFactors = FALSE
  )
  final_shares$scenario <- factor(
    final_shares$scenario, levels = final_shares$scenario
  )

  fig7b <- ggplot2::ggplot(
    final_shares,
    ggplot2::aes(x = scenario, y = share, fill = scenario)
  ) +
    ggplot2::geom_col(width = 0.65, show.legend = FALSE) +
    ggplot2::geom_text(
      ggplot2::aes(label = sprintf("%.2f%%", share)),
      hjust = -0.15, size = 3.2
    ) +
    ggplot2::scale_fill_manual(values = scenario_colours) +
    ggplot2::scale_y_continuous(
      limits = c(0, 100), labels = pct_axis,
      expand = ggplot2::expansion(mult = c(0, 0.02))
    ) +
    ggplot2::coord_flip() +
    ggplot2::labs(
      title = tr("Illustrative market shares at 2024Q4"),
      subtitle = tr("China's share within China + Asia Pacific Other"),
      x = NULL, y = NULL,
      caption = make_caption(c(
        sprintf(paste(
          tr("M0 fitted: %.2f%%, equal to the observed share by OLS construction (see Figure 7a);"),
          tr("fitted minus M0 reference: %+.2f pp.")),
          m12$fitted_share_pct, m12$implied_difference_pp),
        tr("Point estimates only; not identified causal counterfactuals.")
      ))
    ) +
    theme_report()

  save_figure(fig7b, "fig07b_scenario_final_shares.png", width = 9, height = 4)

  # ==========================================================
  # 9. CLOSE
  # ==========================================================

  writeLines(
    capture.output(sessionInfo()),
    file.path(output_dir, "session_info_figures.txt")
  )

  cat("\n[DONE] Figures written to", output_dir, "\n")
  cat("No model was estimated. Historical associations, not causal effects.\n")

  invisible(NULL)
}

# Default preserves the original English behavior. Spanish exports never
# overwrite the English files. Set SEMICON_FIG_LANGUAGE=both to render both.
local({
  language <- Sys.getenv("SEMICON_FIG_LANGUAGE", "en")
  stopifnot(language %in% c("en", "es", "both"))
  for (lang in if (language == "both") c("en", "es") else language) {
    run_script21(lang)
  }
})
