#' @importFrom ggplot2 aes ggplot
#' @importFrom tibble as_tibble tibble
#' @importFrom tinytable tt
NULL

#' @export
tidy <- function(x, ...) UseMethod("tidy")
#' @export
glance <- function(x, ...) UseMethod("glance")

# Phase 2: interpretation tables (agriWaveInfer pattern).
# tidy() = one row per estimable unit; glance() = one row.
# Uncertainty is labelled when interval columns exist and its absence is
# declared otherwise; predictive performance is never presented as causal.

.smf_props <- function(x) {
  nms <- tryCatch(names(S7::props(x)), error = function(e) character())
  stats::setNames(lapply(nms, function(n) tryCatch(S7::prop(x, n), error = function(e) NULL)), nms)
}
.smf_df_props <- function(x) {
  pr <- .smf_props(x)
  pr[vapply(pr, is.data.frame, logical(1))]
}
.smf_scalar_table <- function(x) {
  pr <- .smf_props(x)
  keep <- vapply(pr, function(z) is.atomic(z) && length(z) == 1L, logical(1))
  if (!any(keep)) return(tibble::tibble())
  tibble::as_tibble(lapply(pr[keep], function(z) if (is.factor(z)) as.character(z) else z))
}
.smf_uncertainty_note <- function(df) {
  cn <- tolower(names(df))
  has <- any(grepl("conf\\.|_lo|_hi|lower|upper|std\\.error|mcse|_se$|interval", cn))
  if (has) "Interval/uncertainty columns are shown as stored; see the producing function for method and level."
  else "Uncertainty not reported in this table: point values only, do not read differences as established."
}
.smf_tidy_impl <- function(x, component = NULL, ...) {
  dfs <- .smf_df_props(x)
  if (!is.null(component)) {
    if (!component %in% names(dfs))
      cli::cli_abort("Component {.val {component}} is not a data-frame component of this result. Available: {.val {names(dfs)}}.")
    out <- tibble::as_tibble(dfs[[component]])
  } else if (length(dfs)) {
    pref <- c("metrics","performance","summary","archive","aggregate","checks",
              "diagnostics","values","estimates","fold_results","outer_results")
    nm <- intersect(pref, names(dfs)); nm <- if (length(nm)) nm[1] else names(dfs)[1]
    out <- tibble::as_tibble(dfs[[nm]])
    attr(out, "smf_component") <- nm
  } else {
    out <- .smf_scalar_table(x)
  }
  attr(out, "smf_uncertainty") <- .smf_uncertainty_note(out)
  attr(out, "smf_na_counts") <- vapply(out, function(z) sum(is.na(z)), integer(1))
  out
}
.smf_glance_impl <- function(x, ...) {
  out <- .smf_scalar_table(x)
  dfs <- .smf_df_props(x)
  extra <- list(result_class = sub(".*::", "", class(x)[1]),
                n_table_components = length(dfs))
  if (length(dfs)) extra$n_rows_primary <- nrow(.smf_tidy_impl(x))
  for (nm in names(extra)) out[[nm]] <- extra[[nm]]
  if (!nrow(out)) out <- tibble::as_tibble(extra)
  out
}

.smf_table_classes <- function() list(
  ExperimentResult, ExternalValidationResult, BenchmarkResult, TuningResult,
  NestedTuningResult, ResampleResult, BootstrapResult, CalibrationResult,
  ConformalResult, BayesFitResult, BayesianDiagnosticResult, ExplainResult,
  ExplanationStabilityResult, FeatureSelectionResult, DataAuditResult,
  DiagnosticResult, PredictionResult, FitResult, ReportingResult,
  ReleaseCandidateAudit, BundleValidationResult, BatchPredictionResult,
  DLFitResult, DLEnsembleResult, DLUncertaintyResult, UncertaintyDecomposition
)
for (.cls in .smf_table_classes()) {
  S7::method(tidy, .cls) <- function(x, component = NULL, ...) .smf_tidy_impl(x, component, ...)
  S7::method(glance, .cls) <- function(x, ...) .smf_glance_impl(x, ...)
  S7::method(as_tibble, .cls) <- function(x, ...) .smf_tidy_impl(x, ...)
  S7::method(as.data.frame, .cls) <- function(x, row.names = NULL, optional = FALSE, ...) as.data.frame(.smf_tidy_impl(x, ...))
}
rm(.cls)

#' Interpretation table for a sciModelFlowR result
#'
#' Extracts a tidy data frame (one row per estimable unit) with declared
#' uncertainty status. Predictive performance does not establish causal effects.
#' @param x A sciModelFlowR result object.
#' @param component Optional data-frame component name.
#' @param ... Passed to methods.
#' @return A tibble with `smf_uncertainty` and `smf_na_counts` attributes.
#' @export
smf_interpret_table <- function(x, component = NULL, ...) {
  out <- tidy(x, component = component, ...)
  attr(out, "smf_interpretation") <-
    "Predictive/descriptive quantities under the declared design; not causal effects."
  out
}

#' Render a sciModelFlowR result as a formatted table
#'
#' Single tinytable renderer (HTML, LaTeX, Typst, Markdown) with automatic
#' notes on uncertainty and non-causal interpretation.
#' @param x A sciModelFlowR result object or data frame.
#' @param component Optional data-frame component name.
#' @param digits Rounding digits for numeric columns.
#' @param format Output format.
#' @param caption Optional caption.
#' @param ... Passed to [smf_interpret_table()].
#' @return A tinytable object, or a tibble for `format = "tibble"`.
#' @export
smf_table <- function(x, component = NULL, digits = 3L,
                      format = c("tinytable","html","latex","typst","markdown","tibble"),
                      caption = NULL, ...) {
  format <- match.arg(format)
  df <- if (is.data.frame(x)) tibble::as_tibble(x) else smf_interpret_table(x, component, ...)
  note <- attr(df, "smf_uncertainty"); if (is.null(note)) note <- .smf_uncertainty_note(df)
  num <- vapply(df, is.numeric, logical(1))
  df[num] <- lapply(df[num], round, digits = as.integer(digits))
  if (format == "tibble") return(df)
  notes <- c(note, "Predictive/descriptive quantities under the declared design; not causal effects.")
  tt_out <- tinytable::tt(as.data.frame(df), caption = caption, notes = notes)
  tt_out <- tinytable::style_tt(tt_out, fontsize = 0.9)
  if (format == "tinytable") return(tt_out)
  tinytable::save_tt(tt_out, output = format)
}
