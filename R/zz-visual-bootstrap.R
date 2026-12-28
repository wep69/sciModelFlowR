# Phase 3: publication graphics and bootstrap inference diagnostics.
# Graphics never invent uncertainty: intervals are drawn only when stored in
# the result, otherwise the caption declares point values only. Predictive
# performance is descriptive under the declared design, never causal.

#' Colour-blind-safe sciModelFlowR palette
#'
#' Okabe-Ito qualitative palette. More than eight colours are interpolated
#' with a warning because category identity then needs a second encoding
#' (shape, linetype, or direct labels), not colour alone.
#' @param n Number of colours, or `NULL` for the full palette.
#' @return Character vector of hex colours.
#' @export
smf_palette <- function(n = NULL) {
  pal <- c(black = "#000000", orange = "#E69F00", sky_blue = "#56B4E9",
           bluish_green = "#009E73", yellow = "#F0E442", blue = "#0072B2",
           vermillion = "#D55E00", reddish_purple = "#CC79A7")
  if (is.null(n)) return(pal)
  n <- as.integer(n)
  if (length(n) != 1L || is.na(n) || n < 1L) cli::cli_abort("{.arg n} must be a positive integer.")
  if (n <= length(pal)) return(unname(pal[seq_len(n)]))
  cli::cli_warn("More than eight categories: colours are interpolated; add shape, linetype, or direct labels so colour is not the only encoding.")
  grDevices::colorRampPalette(unname(pal))(n)
}

#' Publication theme for sciModelFlowR graphics
#' @param base_size Base font size in points.
#' @param base_family Base font family.
#' @param ink Text/axis colour.
#' @param paper Panel/background colour.
#' @param accent Accent colour for titles/rules.
#' @param grid Draw major grid lines.
#' @return A ggplot2 theme.
#' @export
theme_smf <- function(base_size = 11, base_family = "", ink = "#1B2A41",
                      paper = "white", accent = "#0072B2", grid = TRUE) {
  th <- ggplot2::theme_minimal(base_size = base_size, base_family = base_family)
  th + ggplot2::theme(
    text = ggplot2::element_text(colour = ink),
    plot.title = ggplot2::element_text(face = "bold", size = base_size * 1.15,
                                       colour = ink, margin = ggplot2::margin(b = 4)),
    plot.subtitle = ggplot2::element_text(size = base_size * 0.95, colour = ink,
                                          margin = ggplot2::margin(b = 8)),
    plot.caption = ggplot2::element_text(size = base_size * 0.78, colour = "#52606D",
                                         hjust = 0, margin = ggplot2::margin(t = 8)),
    axis.title = ggplot2::element_text(face = "bold", size = base_size * 0.95),
    axis.text = ggplot2::element_text(colour = ink),
    axis.line = ggplot2::element_line(colour = ink, linewidth = 0.45),
    axis.ticks = ggplot2::element_line(colour = ink, linewidth = 0.35),
    panel.background = ggplot2::element_rect(fill = paper, colour = NA),
    plot.background = ggplot2::element_rect(fill = paper, colour = NA),
    panel.grid.major = if (isTRUE(grid)) ggplot2::element_line(colour = "#D9E2EC", linewidth = 0.35) else ggplot2::element_blank(),
    panel.grid.minor = ggplot2::element_blank(),
    strip.background = ggplot2::element_rect(fill = "#EAF2F8", colour = NA),
    strip.text = ggplot2::element_text(face = "bold", colour = ink),
    legend.position = "bottom",
    legend.title = ggplot2::element_text(face = "bold", size = base_size * 0.9),
    legend.key = ggplot2::element_rect(fill = paper, colour = NA),
    plot.title.position = "plot",
    plot.caption.position = "plot"
  )
}

#' @rdname theme_smf
#' @export
theme_smf_pub <- function(...) theme_smf(...)

#' sciModelFlowR colour scales
#' @param discrete Discrete or continuous scale.
#' @param ... Passed to the ggplot2 scale.
#' @return A ggplot2 scale.
#' @export
scale_colour_smf <- function(discrete = TRUE, ...) {
  if (isTRUE(discrete)) ggplot2::scale_colour_manual(values = unname(smf_palette()), ...)
  else ggplot2::scale_colour_gradientn(colours = c("#F2F7FB", "#56B4E9", "#0072B2", "#08306B"), ...)
}
#' @rdname scale_colour_smf
#' @export
scale_color_smf <- function(...) scale_colour_smf(...)
#' @rdname scale_colour_smf
#' @export
scale_fill_smf <- function(discrete = TRUE, ...) {
  if (isTRUE(discrete)) ggplot2::scale_fill_manual(values = unname(smf_palette()), ...)
  else ggplot2::scale_fill_gradientn(colours = c("#F2F7FB", "#56B4E9", "#0072B2", "#08306B"), ...)
}

.smf_pretty_label <- function(z) {
  z <- gsub("[._]+", " ", as.character(z))
  paste0(toupper(substr(z, 1, 1)), substr(z, 2, nchar(z)))
}
.smf_class_label <- function(x) sub(".*::", "", class(x)[1])
.smf_finish_plot <- function(p, title, subtitle = NULL, caption = NULL,
                             alt = NULL, n_plotted = NA_integer_,
                             n_omitted = 0L, uncertainty = NULL) {
  if (is.null(caption)) caption <- uncertainty
  if (!is.null(caption) && nzchar(caption)) {
    caption <- paste(caption, "Predictive/descriptive quantities under the declared design; not causal effects.")
  } else {
    caption <- "Predictive/descriptive quantities under the declared design; not causal effects."
  }
  if (is.null(alt) || !nzchar(alt)) alt <- paste0(title, ". ", caption)
  caption <- paste(strwrap(caption, width = 105), collapse = "\n")
  p <- p + theme_smf() +
    ggplot2::labs(title = title, subtitle = subtitle, caption = caption, alt = alt)
  attr(p, "smf_alt_text") <- alt
  attr(p, "smf_n_plotted") <- as.integer(n_plotted)
  attr(p, "smf_n_omitted_na") <- as.integer(n_omitted)
  attr(p, "smf_uncertainty") <- uncertainty
  p
}
.smf_plot_data <- function(df) {
  df <- as.data.frame(df, stringsAsFactors = FALSE)
  keep <- !vapply(df, function(z) is.list(z) && !is.data.frame(z), logical(1))
  df[, keep, drop = FALSE]
}
.smf_first_col <- function(df, candidates, predicate = function(z) TRUE) {
  hit <- intersect(candidates, names(df))
  hit <- hit[vapply(hit, function(nm) predicate(df[[nm]]), logical(1))]
  if (length(hit)) hit[1] else NULL
}
.smf_interval_cols <- function(df) {
  pairs <- list(c("conf.low", "conf.high"), c("lower", "upper"),
                c("ci_lower", "ci_upper"), c("lower_ci", "upper_ci"),
                c("interval_lower", "interval_upper"), c("lo", "hi"))
  for (pr in pairs) if (all(pr %in% names(df)) && all(vapply(df[pr], is.numeric, logical(1)))) return(pr)
  lo <- grep("(_lo|_lower|\\.low)$", names(df), value = TRUE)
  for (l in lo) {
    stem <- sub("(_lo|_lower|\\.low)$", "", l)
    for (suffix in c("_hi", "_upper", ".high")) {
      u <- paste0(stem, suffix)
      if (u %in% names(df) && is.numeric(df[[l]]) && is.numeric(df[[u]])) return(c(l, u))
    }
  }
  NULL
}

.smf_generic_autoplot <- function(x, component = NULL, title = NULL, ...) {
  df <- tryCatch(.smf_plot_data(tidy(x, component = component)),
                 error = function(e) data.frame())
  cls <- .smf_class_label(x)
  if (is.null(title)) title <- paste(.smf_pretty_label(gsub("Result$", "", cls)), "result")
  uncertainty <- attr(df, "smf_uncertainty")
  if (is.null(uncertainty)) uncertainty <- .smf_uncertainty_note(df)
  if (!nrow(df) || !ncol(df)) {
    p <- ggplot2::ggplot(data.frame(x = 0, y = 0, label = "No plottable table component stored in this result."),
                         ggplot2::aes(x = .data$x, y = .data$y, label = .data$label)) +
      ggplot2::geom_text(size = 4) + ggplot2::theme_void()
    return(.smf_finish_plot(p, title, caption = "No numeric or categorical table component is stored; nothing was imputed for display.",
                            n_plotted = 0L, uncertainty = uncertainty))
  }
  interval <- .smf_interval_cols(df)
  numeric_cols <- names(df)[vapply(df, is.numeric, logical(1))]
  value_candidates <- c("estimate", "value", "mean", "median", "score", "importance",
                        "selection_frequency", "frequency", "rmse", "mae", "accuracy",
                        "log_loss", "coverage", "width", "mean_importance")
  value <- .smf_first_col(df, value_candidates, is.numeric)
  if (is.null(value)) {
    cand <- setdiff(numeric_cols, c(interval, "n", "n_rows", "row_id", "id", "fold", "seed"))
    cand <- cand[!grepl("(^|_)(se|sd|var|mcse)$|std\\.error", cand)]
    if (length(cand)) value <- cand[1]
  }
  label <- .smf_first_col(df, c("metric", "model", "candidate", "feature", "term",
                                "parameter", "statistic", "class", "name", "component",
                                "fold_id", "id", "check", "item"),
                          function(z) is.character(z) || is.factor(z))
  if (is.null(label)) {
    chars <- names(df)[vapply(df, function(z) is.character(z) || is.factor(z), logical(1))]
    if (length(chars)) label <- chars[1]
  }

  if (!is.null(label) && !is.null(value)) {
    d <- data.frame(label = as.character(df[[label]]), value = as.numeric(df[[value]]),
                    stringsAsFactors = FALSE)
    if (!is.null(interval)) {
      d$lower <- as.numeric(df[[interval[1]]]); d$upper <- as.numeric(df[[interval[2]]])
    }
    omitted <- sum(!is.finite(d$value))
    d <- d[is.finite(d$value), , drop = FALSE]
    if (nrow(d) > 60L) {
      d <- d[order(-abs(d$value)), , drop = FALSE][seq_len(60L), , drop = FALSE]
      uncertainty <- paste(uncertainty, "Display truncated to the 60 largest absolute values; the stored table is unchanged.")
    }
    d$label <- factor(d$label, levels = d$label[order(d$value)])
    p <- ggplot2::ggplot(d, ggplot2::aes(x = .data$value, y = .data$label)) +
      ggplot2::geom_col(fill = "#56B4E9", colour = "#0072B2", width = 0.45) +
      ggplot2::geom_point(colour = "#1B2A41", size = 2)
    if (!is.null(interval) && any(is.finite(d$lower) & is.finite(d$upper))) {
      p <- p + ggplot2::geom_errorbar(ggplot2::aes(xmin = .data$lower, xmax = .data$upper),
                                      orientation = "y", width = 0.22, colour = "#1B2A41", linewidth = 0.55)
      uncertainty <- paste0("Horizontal bars are the stored ", interval[1], "/", interval[2],
                            " interval columns; see the producing function for method and level.")
    }
    p <- p + ggplot2::labs(x = .smf_pretty_label(value), y = NULL)
    alt <- sprintf("%s: %d %s values plotted; range %.4g to %.4g. %s",
                   title, nrow(d), value, min(d$value), max(d$value), uncertainty)
    return(.smf_finish_plot(p, title, caption = uncertainty, alt = alt,
                            n_plotted = nrow(d), n_omitted = omitted,
                            uncertainty = uncertainty))
  }

  if (length(numeric_cols) >= 2L) {
    xy <- numeric_cols[1:2]
    d <- data.frame(x = as.numeric(df[[xy[1]]]), y = as.numeric(df[[xy[2]]]))
    omitted <- sum(!is.finite(d$x) | !is.finite(d$y))
    d <- d[is.finite(d$x) & is.finite(d$y), , drop = FALSE]
    n_total <- nrow(d)
    if (nrow(d) > 5000L) {
      idx <- unique(round(seq(1, nrow(d), length.out = 5000L)))
      d <- d[idx, , drop = FALSE]
      uncertainty <- paste(uncertainty, sprintf("Display downsampled deterministically to %d of %d finite points.", nrow(d), n_total))
    }
    p <- ggplot2::ggplot(d, ggplot2::aes(x = .data$x, y = .data$y)) +
      ggplot2::geom_point(colour = "#0072B2", alpha = 0.72, size = 1.8) +
      ggplot2::labs(x = .smf_pretty_label(xy[1]), y = .smf_pretty_label(xy[2]))
    alt <- sprintf("%s: scatter of %s against %s, %d points. %s", title, xy[2], xy[1], nrow(d), uncertainty)
    return(.smf_finish_plot(p, title, caption = uncertainty, alt = alt,
                            n_plotted = nrow(d), n_omitted = omitted,
                            uncertainty = uncertainty))
  }

  if (length(numeric_cols) == 1L) {
    v <- as.numeric(df[[numeric_cols[1]]]); omitted <- sum(!is.finite(v)); v <- v[is.finite(v)]
    d <- data.frame(value = v)
    p <- ggplot2::ggplot(d, ggplot2::aes(x = .data$value)) +
      ggplot2::geom_histogram(bins = min(40L, max(8L, ceiling(sqrt(length(v))))),
                              fill = "#56B4E9", colour = "white") +
      ggplot2::labs(x = .smf_pretty_label(numeric_cols[1]), y = "Count")
    alt <- sprintf("%s: histogram of %s, %d finite values, median %.4g. %s",
                   title, numeric_cols[1], length(v), stats::median(v), uncertainty)
    return(.smf_finish_plot(p, title, caption = uncertainty, alt = alt,
                            n_plotted = length(v), n_omitted = omitted,
                            uncertainty = uncertainty))
  }

  if (!is.null(label)) {
    tab <- as.data.frame(table(as.character(df[[label]]), useNA = "ifany"), stringsAsFactors = FALSE)
    names(tab) <- c("label", "n"); tab$label[is.na(tab$label)] <- "(missing)"
    tab$label <- factor(tab$label, levels = tab$label[order(tab$n)])
    p <- ggplot2::ggplot(tab, ggplot2::aes(x = .data$n, y = .data$label)) +
      ggplot2::geom_col(fill = "#009E73", width = 0.68) +
      ggplot2::labs(x = "Count", y = NULL)
    return(.smf_finish_plot(p, title, caption = uncertainty,
                            alt = sprintf("%s: counts for %d categories. %s", title, nrow(tab), uncertainty),
                            n_plotted = sum(tab$n), uncertainty = uncertainty))
  }
  .smf_generic_autoplot_empty(title, uncertainty)
}
.smf_generic_autoplot_empty <- function(title, uncertainty) {
  p <- ggplot2::ggplot(data.frame(x = 0, y = 0, label = "No plottable values stored."),
                       ggplot2::aes(x = .data$x, y = .data$y, label = .data$label)) +
    ggplot2::geom_text(size = 4) + ggplot2::theme_void()
  .smf_finish_plot(p, title, caption = uncertainty, n_plotted = 0L, uncertainty = uncertainty)
}

# --- Bootstrap summary / diagnostics ---------------------------------------
.smf_bootstrap_summary <- function(x) {
  est <- as.data.frame(x@estimates)
  stats <- names(x@original)
  interval <- as.matrix(x@interval)
  effective <- attr(interval, "effective_method")
  if (is.null(effective)) effective <- rep(x@spec@interval, length(stats))
  names(effective) <- stats
  rows <- lapply(stats, function(nm) {
    z <- as.numeric(est[[nm]]); z <- z[is.finite(z)]
    data.frame(
      statistic = nm,
      estimate = as.numeric(x@original[[nm]]),
      boot_mean = if (length(z)) mean(z) else NA_real_,
      bias = if (length(z)) mean(z) - as.numeric(x@original[[nm]]) else NA_real_,
      boot_se = if (length(z) > 1L) stats::sd(z) else NA_real_,
      mcse_mean = if (length(z) > 1L) stats::sd(z) / sqrt(length(z)) else NA_real_,
      lower = if (nm %in% rownames(interval)) interval[nm, "lower"] else NA_real_,
      upper = if (nm %in% rownames(interval)) interval[nm, "upper"] else NA_real_,
      level = x@spec@level,
      interval_method = unname(effective[[nm]]),
      requested_interval = x@spec@interval,
      scheme = x@spec@method,
      B_success = x@successful,
      B_failed = x@failed,
      B_attempted = x@successful + x@failed,
      failure_rate = x@failed / max(1L, x@successful + x@failed),
      stringsAsFactors = FALSE
    )
  })
  out <- tibble::as_tibble(do.call(rbind, rows))
  attr(out, "smf_uncertainty") <- sprintf(
    "Bootstrap %s interval at level %.3f under the declared %s scheme; MCSE refers to the bootstrap mean, not to interval endpoints.",
    paste(unique(out$interval_method), collapse = "/"), x@spec@level, x@spec@method)
  attr(out, "smf_na_counts") <- vapply(out, function(z) sum(is.na(z)), integer(1))
  out
}

#' Bootstrap diagnostics with Monte Carlo error and failure accounting
#' @param result A BootstrapResult.
#' @return A tibble, one row per statistic, with overall attributes.
#' @export
smf_bootstrap_diagnostics <- function(result) {
  if (!S7::S7_inherits(result, BootstrapResult)) cli::cli_abort("{.arg result} must be a BootstrapResult.")
  out <- .smf_bootstrap_summary(result)
  B <- result@successful
  guidance <- character()
  if (identical(result@spec@interval, "bca") && B < 1000L)
    guidance <- c(guidance, "BCa with fewer than 1000 successful replicates: endpoint Monte Carlo error may be material; increase B for narrow intervals.")
  if (B < 200L)
    guidance <- c(guidance, "Fewer than 200 successful replicates: interval endpoints are coarse; treat as exploratory.")
  if (result@failed > 0L)
    guidance <- c(guidance, sprintf("%d of %d replicates failed and are excluded from the interval; failures are counted, not hidden.",
                                    result@failed, result@successful + result@failed))
  prov <- tryCatch(result@meta@provenance$bootstrap_diagnostics, error = function(e) NULL)
  if (!is.null(prov) && length(prov$recommendation) && nzchar(prov$recommendation))
    guidance <- c(guidance, prov$recommendation)
  attr(out, "smf_guidance") <- guidance
  attr(out, "smf_failures") <- result@failures
  out
}

#' .632 and .632+ bootstrap error estimators (opt-in)
#'
#' Calculator for already-computed apparent, out-of-bag, and (for .632+)
#' no-information errors. It does not refit models and does not change any
#' default error estimator.
#' @param apparent_error Training/apparent error.
#' @param oob_error Out-of-bag bootstrap error.
#' @param no_information_error Error under no information (required for .632+).
#' @param method `"632"` or `"632plus"`.
#' @return One-row tibble with weight, relative overfitting, and estimate.
#' @export
smf_bootstrap_632 <- function(apparent_error, oob_error, no_information_error = NULL,
                              method = c("632plus", "632")) {
  method <- match.arg(method)
  vals <- c(apparent_error = apparent_error, oob_error = oob_error)
  if (any(!is.finite(vals)) || any(vals < 0)) cli::cli_abort("Errors must be finite and non-negative.")
  if (method == "632plus") {
    if (is.null(no_information_error) || !is.finite(no_information_error) || no_information_error < 0)
      cli::cli_abort("{.arg no_information_error} is required and must be finite and non-negative for .632+.")
    denom <- no_information_error - apparent_error
    rel <- if (denom <= 0) 0 else min(1, max(0, (oob_error - apparent_error) / denom))
    w <- 0.632 / (1 - 0.368 * rel)
  } else {
    rel <- NA_real_; w <- 0.632
  }
  tibble::tibble(method = method, apparent_error = apparent_error,
                 oob_error = oob_error,
                 no_information_error = if (is.null(no_information_error)) NA_real_ else no_information_error,
                 relative_overfitting = rel, weight_oob = w,
                 estimate = (1 - w) * apparent_error + w * oob_error)
}

#' Nogueira stability index for feature selection
#' @param selection Binary matrix/data frame: rows are resamples, columns features.
#' @return One-row tibble with the index and its ingredients.
#' @export
smf_selection_stability <- function(selection) {
  m <- as.matrix(selection)
  if (!is.numeric(m) && !is.logical(m)) cli::cli_abort("{.arg selection} must be a binary matrix or data frame.")
  m <- matrix(as.numeric(m), nrow = nrow(m), dimnames = dimnames(m))
  if (nrow(m) < 2L || ncol(m) < 1L) cli::cli_abort("At least two resamples and one feature are required.")
  if (anyNA(m) || any(!m %in% c(0, 1))) cli::cli_abort("{.arg selection} must contain only 0/1 without missing values.")
  B <- nrow(m); p <- ncol(m); kbar <- mean(rowSums(m)); phat <- colMeans(m)
  s2 <- B / (B - 1) * phat * (1 - phat)
  denom <- (kbar / p) * (1 - kbar / p)
  degenerate <- denom <= 0
  index <- if (degenerate) 1 else 1 - mean(s2) / denom
  tibble::tibble(stability_nogueira = index, n_resamples = B, n_features = p,
                 mean_selected = kbar, degenerate = degenerate)
}

#' Known-truth bootstrap coverage simulation
#'
#' Failures count in the attempted denominator. Coverage is reported with its
#' Monte Carlo standard error and an undercoverage flag; a flag is evidence
#' about the procedure under the simulated design, not a universal guarantee.
#' @param simulate Function of simulation index returning a data frame.
#' @param statistic Function returning a named numeric statistic.
#' @param truth Named numeric true values.
#' @param spec A BootstrapSpec.
#' @param n_sim Number of simulations attempted.
#' @param seed Base seed.
#' @param design Declared design.
#' @param override Passed to [smf_bootstrap()].
#' @return Tibble, one row per statistic.
#' @export
smf_bootstrap_coverage <- function(simulate, statistic, truth, spec, n_sim = 200L,
                                   seed = 260915L, design = smf_design_spec(),
                                   override = FALSE) {
  if (!is.function(simulate) || !is.function(statistic)) cli::cli_abort("{.arg simulate} and {.arg statistic} must be functions.")
  if (!is.numeric(truth) || is.null(names(truth)) || any(!is.finite(truth))) cli::cli_abort("{.arg truth} must be a named finite numeric vector.")
  n_sim <- as.integer(n_sim)
  if (length(n_sim) != 1L || is.na(n_sim) || n_sim < 1L) cli::cli_abort("{.arg n_sim} must be a positive integer.")
  covered <- matrix(NA, nrow = n_sim, ncol = length(truth), dimnames = list(NULL, names(truth)))
  failures <- list()
  for (i in seq_len(n_sim)) {
    ans <- tryCatch({
      d <- smf_with_seed(seed + i - 1L, simulate(i))
      spec_i <- BootstrapSpec(method = spec@method, n_resamples = spec@n_resamples,
                              sampling_unit = spec@sampling_unit, block_length = spec@block_length,
                              statistic = spec@statistic, interval = spec@interval,
                              level = spec@level, seed = as.integer(seed + 100000L + i),
                              parameters = spec@parameters)
      smf_bootstrap(d, spec_i, statistic, design = design, override = override)
    }, error = function(e) e)
    if (inherits(ans, "error")) {
      failures[[length(failures) + 1L]] <- list(simulation = i, message = conditionMessage(ans))
    } else {
      iv <- as.matrix(ans@interval)
      for (nm in names(truth)) {
        if (nm %in% rownames(iv)) covered[i, nm] <- is.finite(iv[nm, "lower"]) && is.finite(iv[nm, "upper"]) &&
          truth[[nm]] >= iv[nm, "lower"] && truth[[nm]] <= iv[nm, "upper"]
      }
    }
  }
  rows <- lapply(names(truth), function(nm) {
    z <- covered[, nm]; ok <- !is.na(z)
    cov_attempted <- sum(z, na.rm = TRUE) / n_sim
    mcse <- sqrt(cov_attempted * (1 - cov_attempted) / n_sim)
    data.frame(statistic = nm, truth = truth[[nm]], level = spec@level,
               coverage_attempted = cov_attempted,
               coverage_successful = if (any(ok)) mean(z[ok]) else NA_real_,
               mcse = mcse, n_attempted = n_sim, n_successful = sum(ok),
               n_failed = n_sim - sum(ok),
               undercoverage_flag = cov_attempted + 1.96 * mcse < spec@level,
               stringsAsFactors = FALSE)
  })
  out <- tibble::as_tibble(do.call(rbind, rows))
  attr(out, "smf_failures") <- failures
  out
}

# Specialised tidy/glance for bootstrap: interval summary by default.
S7::method(tidy, BootstrapResult) <- function(x, component = NULL, ...) {
  if (is.null(component) || identical(component, "interval")) return(.smf_bootstrap_summary(x))
  if (identical(component, "estimates")) {
    out <- tibble::as_tibble(x@estimates)
    attr(out, "smf_uncertainty") <- "Bootstrap replicate estimates; use component='interval' for the labelled interval summary."
    return(out)
  }
  if (identical(component, "stability")) return(tibble::as_tibble(x@stability))
  cli::cli_abort("Component {.val {component}} is not available for BootstrapResult. Available: interval, estimates, stability.")
}
S7::method(glance, BootstrapResult) <- function(x, ...) {
  tibble::tibble(result_class = "BootstrapResult", scheme = x@spec@method,
                 interval_method = x@spec@interval, level = x@spec@level,
                 B_success = x@successful, B_failed = x@failed,
                 failure_rate = x@failed / max(1L, x@successful + x@failed),
                 n_statistics = length(x@original))
}

# --- autoplot / plot --------------------------------------------------------
#' Plot a sciModelFlowR result
#'
#' `autoplot()` returns a composable ggplot; `plot()` draws it and returns it
#' invisibly. Intervals are drawn only when stored in the result; otherwise
#' the caption declares point values only. Alt text is attached as the
#' `smf_alt_text` attribute and in the plot labels.
#' @param object A sciModelFlowR result.
#' @param component Optional table component.
#' @param type Plot type; `"auto"` chooses the class default.
#' @param ... Passed to methods.
#' @return A ggplot object.
#' @importFrom ggplot2 autoplot
#' @export
ggplot2::autoplot

.smf_bootstrap_autoplot <- function(x, type = c("auto", "distribution", "estimate", "stability"), ...) {
  type <- match.arg(type); if (type == "auto") type <- "distribution"
  summ <- .smf_bootstrap_summary(x)
  uncertainty <- attr(summ, "smf_uncertainty")
  if (type == "estimate") {
    d <- as.data.frame(summ)
    d$statistic <- factor(d$statistic, levels = d$statistic[order(d$estimate)])
    p <- ggplot2::ggplot(d, ggplot2::aes(x = .data$estimate, y = .data$statistic)) +
      ggplot2::geom_errorbar(ggplot2::aes(xmin = .data$lower, xmax = .data$upper),
                             orientation = "y", width = 0.22, colour = "#1B2A41", linewidth = 0.6) +
      ggplot2::geom_point(colour = "#0072B2", size = 2.6) +
      ggplot2::labs(x = "Estimate with bootstrap interval", y = NULL)
    return(.smf_finish_plot(p, "Bootstrap estimates", caption = uncertainty,
                            alt = sprintf("Bootstrap estimates for %d statistics with %s intervals. %s",
                                          nrow(d), paste(unique(d$interval_method), collapse = "/"), uncertainty),
                            n_plotted = nrow(d), uncertainty = uncertainty))
  }
  if (type == "stability") {
    d <- as.data.frame(x@stability)
    p <- ggplot2::ggplot(d, ggplot2::aes(x = .data$B, y = .data$width, colour = .data$statistic)) +
      ggplot2::geom_line(linewidth = 0.8) + ggplot2::geom_point(size = 1.8) +
      scale_colour_smf() +
      ggplot2::labs(x = "Successful replicates (B)", y = "Interval width", colour = "Statistic")
    return(.smf_finish_plot(p, "Bootstrap interval stability", caption = uncertainty,
                            alt = sprintf("Bootstrap interval width against replicate count for %d statistics. %s",
                                          length(unique(d$statistic)), uncertainty),
                            n_plotted = nrow(d), uncertainty = uncertainty))
  }
  est <- as.data.frame(x@estimates)
  long <- do.call(rbind, lapply(names(est), function(nm)
    data.frame(statistic = nm, value = as.numeric(est[[nm]]), stringsAsFactors = FALSE)))
  omitted <- sum(!is.finite(long$value)); long <- long[is.finite(long$value), , drop = FALSE]
  marks <- as.data.frame(summ)
  p <- ggplot2::ggplot(long, ggplot2::aes(x = .data$value)) +
    ggplot2::geom_histogram(bins = min(40L, max(10L, ceiling(sqrt(nrow(long))))),
                            fill = "#56B4E9", colour = "white") +
    ggplot2::geom_vline(data = marks, ggplot2::aes(xintercept = .data$estimate),
                        colour = "#D55E00", linewidth = 0.9) +
    ggplot2::geom_vline(data = marks, ggplot2::aes(xintercept = .data$lower),
                        colour = "#1B2A41", linetype = "dashed", linewidth = 0.6) +
    ggplot2::geom_vline(data = marks, ggplot2::aes(xintercept = .data$upper),
                        colour = "#1B2A41", linetype = "dashed", linewidth = 0.6) +
    ggplot2::facet_wrap(~statistic, scales = "free") +
    ggplot2::labs(x = "Bootstrap replicate estimate", y = "Count")
  .smf_finish_plot(p, "Bootstrap distribution",
                   subtitle = "Orange: original estimate. Dashed: interval endpoints.",
                   caption = uncertainty,
                   alt = sprintf("Bootstrap distributions for %d statistics from %d successful replicates; %d failed. %s",
                                 length(unique(long$statistic)), x@successful, x@failed, uncertainty),
                   n_plotted = nrow(long), n_omitted = omitted, uncertainty = uncertainty)
}

.smf_experiment_autoplot <- function(x, type = c("auto", "observed_predicted", "residuals", "calibration", "metrics"), ...) {
  type <- match.arg(type)
  if (type == "metrics") return(.smf_generic_autoplot(x, component = NULL, title = "Experiment metrics", ...))
  if (type == "auto") {
    y <- x@prediction@truth; p <- x@prediction@estimate
    type <- if (is.numeric(y) && is.numeric(p)) "observed_predicted"
            else if (!is.null(x@prediction@probabilities)) "calibration" else "metrics"
    if (type == "metrics") return(.smf_generic_autoplot(x, title = "Experiment metrics", ...))
  }
  smf_plot(x, type = type)
}

.smf_prediction_autoplot <- function(x, type = c("auto", "observed_predicted", "distribution"), ...) {
  type <- match.arg(type)
  y <- x@truth; p <- x@estimate
  if (type != "distribution" && is.numeric(y) && is.numeric(p) && length(y) == length(p)) {
    d <- data.frame(observed = as.numeric(y), predicted = as.numeric(p))
    omitted <- sum(!is.finite(d$observed) | !is.finite(d$predicted))
    d <- d[is.finite(d$observed) & is.finite(d$predicted), , drop = FALSE]
    n_total <- nrow(d)
    if (nrow(d) > 5000L) d <- d[unique(round(seq(1, nrow(d), length.out = 5000L))), , drop = FALSE]
    unc <- "Point predictions only; no prediction interval is drawn unless stored separately."
    if (n_total > nrow(d)) unc <- paste(unc, sprintf("Display downsampled deterministically to %d of %d finite points.", nrow(d), n_total))
    plt <- ggplot2::ggplot(d, ggplot2::aes(x = .data$observed, y = .data$predicted)) +
      ggplot2::geom_point(colour = "#0072B2", alpha = 0.72, size = 1.8) +
      ggplot2::geom_abline(slope = 1, intercept = 0, linetype = "dashed", colour = "#D55E00", linewidth = 0.7) +
      ggplot2::labs(x = "Observed", y = "Predicted")
    return(.smf_finish_plot(plt, "Observed versus predicted", caption = unc,
                            alt = sprintf("Observed versus predicted scatter, %d points, dashed identity line. %s", nrow(d), unc),
                            n_plotted = nrow(d), n_omitted = omitted, uncertainty = unc))
  }
  .smf_generic_autoplot(x, title = "Prediction result", ...)
}

.smf_diagnostic_autoplot <- function(x, type = c("auto", "residuals", "checks"), ...) {
  type <- match.arg(type)
  if (type != "checks" && is.numeric(x@residuals) && is.numeric(x@fitted) &&
      length(x@residuals) == length(x@fitted)) {
    d <- data.frame(fitted = as.numeric(x@fitted), residual = as.numeric(x@residuals))
    omitted <- sum(!is.finite(d$fitted) | !is.finite(d$residual))
    d <- d[is.finite(d$fitted) & is.finite(d$residual), , drop = FALSE]
    unc <- "Residuals are observed minus predicted on the stored response scale; no uncertainty band is implied."
    plt <- ggplot2::ggplot(d, ggplot2::aes(x = .data$fitted, y = .data$residual)) +
      ggplot2::geom_point(colour = "#0072B2", alpha = 0.72, size = 1.8) +
      ggplot2::geom_hline(yintercept = 0, linetype = "dashed", colour = "#D55E00", linewidth = 0.7) +
      ggplot2::labs(x = "Fitted", y = "Residual")
    return(.smf_finish_plot(plt, "Residual diagnostic", caption = unc,
                            alt = sprintf("Residuals against fitted values, %d points. %s", nrow(d), unc),
                            n_plotted = nrow(d), n_omitted = omitted, uncertainty = unc))
  }
  .smf_generic_autoplot(x, title = "Diagnostic result", ...)
}

.smf_uncertainty_autoplot <- function(x, ...) {
  comps <- list(aleatoric = x@aleatoric, epistemic = x@epistemic, total = x@total)
  lens <- vapply(comps, length, integer(1)); n <- max(lens)
  if (!n || any(!lens %in% c(1L, n))) return(.smf_generic_autoplot(x, title = "Uncertainty decomposition", ...))
  d <- do.call(rbind, lapply(names(comps), function(nm)
    data.frame(component = nm, index = seq_len(n), value = rep(as.numeric(comps[[nm]]), length.out = n),
               stringsAsFactors = FALSE)))
  omitted <- sum(!is.finite(d$value)); d <- d[is.finite(d$value), , drop = FALSE]
  unc <- sprintf("Decomposition method: %s; identified = %s. Components are shown as stored and are not interchangeable with other interval types.",
                 x@method, x@identified)
  p <- ggplot2::ggplot(d, ggplot2::aes(x = .data$index, y = .data$value, colour = .data$component)) +
    ggplot2::geom_line(linewidth = 0.8) + ggplot2::geom_point(size = 1.6) +
    scale_colour_smf() + ggplot2::labs(x = "Index", y = "Uncertainty component", colour = "Component")
  .smf_finish_plot(p, "Uncertainty decomposition", caption = unc,
                   alt = sprintf("Aleatoric, epistemic, and total uncertainty across %d indices. %s", n, unc),
                   n_plotted = nrow(d), n_omitted = omitted, uncertainty = unc)
}

.smf_autoplot_impl <- function(x, component = NULL, type = "auto", ...) {
  if (S7::S7_inherits(x, BootstrapResult)) return(.smf_bootstrap_autoplot(x, type = type, ...))
  if (S7::S7_inherits(x, ExperimentResult)) return(.smf_experiment_autoplot(x, type = type, ...))
  if (S7::S7_inherits(x, PredictionResult)) return(.smf_prediction_autoplot(x, type = type, ...))
  if (S7::S7_inherits(x, DiagnosticResult)) return(.smf_diagnostic_autoplot(x, type = type, ...))
  if (S7::S7_inherits(x, UncertaintyDecomposition)) return(.smf_uncertainty_autoplot(x, ...))
  .smf_generic_autoplot(x, component = component, ...)
}

for (.cls in .smf_table_classes()) {
  S7::method(autoplot, .cls) <- function(object, component = NULL, type = "auto", ...)
    .smf_autoplot_impl(object, component = component, type = type, ...)
  S7::method(plot, .cls) <- function(x, y = NULL, ...) {
    if (!is.null(y)) cli::cli_abort("{.arg y} is not used for sciModelFlowR result plots.")
    p <- autoplot(x, ...)
    print(p)
    invisible(p)
  }
}
rm(.cls)
