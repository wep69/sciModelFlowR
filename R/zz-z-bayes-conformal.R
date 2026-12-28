# Phase 4: Bayesian effects/sensitivity/SBC, calibration CORP decomposition,
# conformal jackknife+/coverage simulation and applicability domain.
# Native implementations only: optional backends (brms, loo, posterior,
# probably, priorsense, reliabilitydiag) stay in Suggests and are never
# silently substituted. ROPE is never automatic: it must be declared.

.smf_hdi <- function(x, prob) {
  x <- sort(as.numeric(x)[is.finite(x)]); n <- length(x)
  if (n < 2L) return(c(NA_real_, NA_real_))
  k <- max(1L, floor(prob * n))
  if (k >= n) return(c(x[1L], x[n]))
  widths <- x[(k + 1L):n] - x[1L:(n - k)]
  i <- which.min(widths)
  c(x[i], x[i + k])
}

# Effective sample size by Geyer initial positive sequence on autocorrelations.
.smf_ess <- function(x) {
  x <- as.numeric(x); n <- length(x)
  if (n < 4L || stats::sd(x) == 0) return(as.numeric(n))
  max_lag <- min(n - 1L, 1000L)
  rho <- as.numeric(stats::acf(x, lag.max = max_lag, plot = FALSE)$acf)[-1L]
  tau <- 1; k <- 1L
  while (k + 1L <= length(rho)) {
    pair <- rho[k] + rho[k + 1L]
    if (!is.finite(pair) || pair < 0) break
    tau <- tau + 2 * pair; k <- k + 2L
  }
  min(n, n / max(tau, 1 / n))
}

#' Posterior effect summaries with declared ROPE
#'
#' Median/mean/SD, HDI and equal-tailed intervals at each level in `probs`,
#' probability of direction (direct method, no p-value conversion), ESS and
#' MCSE of the mean. `% in ROPE` is computed only when `rope` is declared by
#' the user/domain (a length-2 numeric vector applied to every variable, or a
#' named list of length-2 vectors); there is no automatic ROPE. Without a
#' declared ROPE the column is `NA` and the absence is recorded in the
#' `smf_rope` attribute.
#' @param fit A BayesFitResult.
#' @param variables Optional subset of posterior variables.
#' @param rope Declared ROPE, or `NULL` (default; no ROPE decision).
#' @param threshold Reference value for the probability of direction.
#' @param probs Credible levels for HDI/equal-tailed intervals.
#' @return A data frame, one row per variable.
#' @export
smf_bayes_effects <- function(fit, variables = NULL, rope = NULL,
                              threshold = 0, probs = c(0.89, 0.95)) {
  if (!S7::S7_inherits(fit, BayesFitResult)) cli::cli_abort("{.arg fit} must be a BayesFitResult.")
  if (length(threshold) != 1L || !is.finite(threshold)) cli::cli_abort("{.arg threshold} must be one finite number.")
  if (any(probs <= 0 | probs >= 1)) cli::cli_abort("{.arg probs} must lie in (0, 1).")
  d <- as.matrix(smf_bayes_draws(fit, variables = variables, format = "matrix"))
  if (!ncol(d)) cli::cli_abort("No posterior variables selected.")
  if (is.list(rope)) {
    unknown <- setdiff(names(rope), colnames(d))
    if (length(unknown)) cli::cli_abort("ROPE declared for unknown variable(s): {.val {unknown}}.")
  }
  rope_for <- function(v) {
    if (is.null(rope)) return(NULL)
    r <- if (is.list(rope)) rope[[v]] else rope
    if (is.null(r)) return(NULL)
    r <- as.numeric(r)
    if (length(r) != 2L || any(!is.finite(r)) || r[1L] > r[2L])
      cli::cli_abort("ROPE for {.val {v}} must be a finite length-2 vector with lower <= upper.")
    r
  }
  rows <- lapply(colnames(d), function(v) {
    x <- d[, v]; ess <- .smf_ess(x); r <- rope_for(v)
    out <- data.frame(variable = v, mean = mean(x), median = stats::median(x),
      sd = stats::sd(x), ess = ess, mcse_mean = stats::sd(x) / sqrt(ess),
      pd = max(mean(x > threshold), mean(x < threshold)),
      threshold = threshold, stringsAsFactors = FALSE)
    for (pr in probs) {
      lab <- format(round(100 * pr), trim = TRUE)
      h <- .smf_hdi(x, pr)
      out[[paste0("hdi", lab, "_lo")]] <- h[1L]
      out[[paste0("hdi", lab, "_hi")]] <- h[2L]
      q <- stats::quantile(x, c((1 - pr) / 2, 1 - (1 - pr) / 2), names = FALSE, type = 8)
      out[[paste0("eti", lab, "_lo")]] <- q[1L]
      out[[paste0("eti", lab, "_hi")]] <- q[2L]
    }
    out$pct_rope <- if (is.null(r)) NA_real_ else 100 * mean(x >= r[1L] & x <= r[2L])
    h95 <- .smf_hdi(x, 0.95)
    out$rope_decision <- if (is.null(r)) "not_declared"
      else if (h95[1L] >= r[1L] && h95[2L] <= r[2L]) "accept_hdi_inside_rope"
      else if (h95[2L] < r[1L] || h95[1L] > r[2L]) "reject_hdi_outside_rope"
      else "undecided"
    out
  })
  out <- do.call(rbind, rows); rownames(out) <- NULL
  attr(out, "smf_rope") <- if (is.null(rope))
    "ROPE not declared: pct_rope is NA and no equivalence decision is made. Declare a domain ROPE to obtain one."
    else "ROPE declared by the user; decision compares the 95% HDI with the declared ROPE."
  attr(out, "smf_pd") <- "Probability of direction by the direct method; not a p-value and not converted to one."
  out
}

#' Bayesian R-squared distribution (conjugate backend)
#'
#' Gelman et al. Bayesian R2 as a posterior distribution in [0, 1]:
#' `var(fitted) / (var(fitted) + sigma^2)` per draw, in-sample. Reported as
#' median with HDI/equal-tailed intervals, never as a point alone.
#' @param fit A conjugate_gaussian BayesFitResult.
#' @param probs Credible levels.
#' @return A one-row data frame.
#' @export
smf_bayes_r2 <- function(fit, probs = c(0.89, 0.95)) {
  if (!S7::S7_inherits(fit, BayesFitResult)) cli::cli_abort("{.arg fit} must be a BayesFitResult.")
  if (any(!is.finite(probs)) || any(probs <= 0 | probs >= 1)) cli::cli_abort("{.arg probs} must lie in (0, 1).")
  if (fit@backend != "conjugate_gaussian")
    .smf_abort("BAYES_R2_BACKEND", "Native Bayesian R2 is implemented for the conjugate_gaussian backend; for brms use brms::bayes_R2() explicitly.", class = "smf_capability_error")
  X <- fit@fit$X; d <- fit@draws
  beta <- d[, fit@fit$coefficient_names, drop = FALSE]
  fitted_var <- apply(X %*% t(beta), 2L, stats::var)
  r2 <- fitted_var / (fitted_var + d[, "sigma"]^2)
  out <- data.frame(quantity = "bayes_r2_in_sample", median = stats::median(r2),
    mean = mean(r2), sd = stats::sd(r2), stringsAsFactors = FALSE)
  for (pr in probs) {
    lab <- format(round(100 * pr), trim = TRUE); h <- .smf_hdi(r2, pr)
    out[[paste0("hdi", lab, "_lo")]] <- h[1L]; out[[paste0("hdi", lab, "_hi")]] <- h[2L]
  }
  attr(out, "smf_note") <- "In-sample Bayesian R2 distribution; not out-of-sample predictive performance."
  out
}

# Analytic conjugate posterior draws from stored design (shared by
# sensitivity and SBC so both use exactly the fitted prior family).
.smf_conjugate_draws_xy <- function(X, y, prior, ndraw, seed) {
  p <- ncol(X); n <- nrow(X)
  V0inv <- diag(1 / prior$beta_sd^2, p)
  Vn <- solve(V0inv + crossprod(X))
  mn <- as.numeric(Vn %*% (V0inv %*% prior$mean + crossprod(X, y)))
  an <- prior$shape + n / 2
  bn <- as.numeric(prior$rate + 0.5 * (crossprod(y) +
    crossprod(prior$mean, V0inv %*% prior$mean) - crossprod(mn, solve(Vn, mn))))
  draw_fun <- function() {
    sigma2 <- .smf_inv_gamma(ndraw, an, bn)
    Rbase <- chol(Vn)
    beta <- matrix(stats::rnorm(ndraw * p), ndraw, p) %*% Rbase * sqrt(sigma2)
    beta <- sweep(beta, 2L, mn, "+")
    colnames(beta) <- colnames(X)
    cbind(beta, sigma = sqrt(sigma2))
  }
  if (is.null(seed)) draw_fun() else smf_with_seed(seed, draw_fun())
}

#' Prior-scale sensitivity for the conjugate backend
#'
#' Refits the exact conjugate posterior with the declared prior scale
#' `beta_sd` multiplied by each factor in `scale_factors` and reports the
#' posterior-median shift in units of the base posterior SD plus the HDI
#' width ratio. This is a native prior-scale sensitivity analysis; it is
#' **not** priorsense power-scaling (which remains an optional Suggests
#' backend and is not silently substituted). Shifts above
#' `sensitivity_threshold` posterior SDs are flagged, not treated as proof
#' of prior-data conflict.
#' @param fit A conjugate_gaussian BayesFitResult.
#' @param scale_factors Positive multipliers for `beta_sd`.
#' @param sensitivity_threshold Flag threshold in posterior-SD units.
#' @param ndraws Posterior draws per refit.
#' @param seed Seed for refit draws.
#' @return A data frame, one row per variable x factor.
#' @export
smf_bayes_prior_sensitivity <- function(fit, scale_factors = c(0.5, 2),
                                        sensitivity_threshold = 0.1,
                                        ndraws = 4000L, seed = 260917L) {
  if (!S7::S7_inherits(fit, BayesFitResult)) cli::cli_abort("{.arg fit} must be a BayesFitResult.")
  if (fit@backend != "conjugate_gaussian")
    .smf_abort("BAYES_SENSITIVITY_BACKEND", "Native prior-scale sensitivity is implemented for the conjugate_gaussian backend; for brms use priorsense explicitly.", class = "smf_capability_error")
  if (any(!is.finite(scale_factors) | scale_factors <= 0)) cli::cli_abort("{.arg scale_factors} must be positive.")
  X <- fit@fit$X; y <- fit@fit$y; pr <- fit@fit$prior
  base_prior <- list(mean = pr$mean, beta_sd = pr$beta_sd, shape = pr$shape, rate = pr$rate)
  base <- fit@draws
  rows <- list()
  for (component in c("beta_sd", "sigma_rate")) for (f in scale_factors) {
    pp <- base_prior
    if (component == "beta_sd") pp$beta_sd <- pr$beta_sd * f else pp$rate <- pr$rate * f
    d <- .smf_conjugate_draws_xy(X, y, pp, as.integer(ndraws), seed)
    for (v in colnames(base)) {
      shift <- (stats::median(d[, v]) - stats::median(base[, v])) / stats::sd(base[, v])
      hb <- .smf_hdi(base[, v], 0.95); hd <- .smf_hdi(d[, v], 0.95)
      wr <- diff(hd) / diff(hb)
      # Flag location AND scale sensitivity: a pure width change with a
      # stable median is still prior sensitivity.
      loc <- abs(shift) > sensitivity_threshold
      wid <- is.finite(wr) && (wr < 0.9 || wr > 1 / 0.9)
      rows[[length(rows) + 1L]] <- data.frame(variable = v,
        prior_component = component, scale_factor = f,
        median_shift_sd = shift, hdi95_width_ratio = wr,
        location_flag = loc, width_flag = wid, flagged = loc || wid,
        stringsAsFactors = FALSE)
    }
  }
  out <- do.call(rbind, rows); rownames(out) <- NULL
  attr(out, "smf_method") <- "Native prior-scale refit sensitivity (exact conjugate); not priorsense power-scaling. A flag signals sensitivity, not proof of prior-data conflict."
  out
}

#' Simulation-based calibration for the conjugate backend
#'
#' Simulates parameters from the declared normal-inverse-gamma prior,
#' simulates data on a fixed design, refits the exact posterior and records
#' the rank of each true parameter among posterior draws. Under correct
#' computation ranks are uniform; U-shapes indicate underdispersion and
#' edge peaks bias/autocorrelation. Absence of a detected failure does not
#' prove correctness. Cost is `n_sim` exact refits and is declared up front.
#' @param n_sim Number of SBC simulations.
#' @param n Observations per simulated data set.
#' @param priors Prior list as in [smf_bayesian_spec()] (`beta_mean`,
#'   `beta_sd`, `sigma_shape`, `sigma_rate`); design is intercept + one
#'   standard-normal predictor.
#' @param ndraws Posterior draws per simulation (rank denominator).
#' @param seed Seed; RNG state of the caller is preserved.
#' @return A list with `ranks`, `summary` (chi-square uniformity per
#'   parameter), `warnings` and `provenance`.
#' @export
smf_bayes_sbc <- function(n_sim = 200L, n = 40L, priors = list(),
                          ndraws = 199L, seed = 260917L) {
  n_sim <- as.integer(n_sim); n <- as.integer(n); ndraws <- as.integer(ndraws)
  if (n_sim < 20L || n < 5L || ndraws < 19L) cli::cli_abort("SBC needs n_sim >= 20, n >= 5 and ndraws >= 19.")
  prior <- .smf_conjugate_prior(priors, 2L)
  run <- function() {
    X <- cbind(`(Intercept)` = 1, x = stats::rnorm(n))
    ranks <- matrix(NA_integer_, n_sim, 3L,
      dimnames = list(NULL, c("(Intercept)", "x", "sigma")))
    for (s in seq_len(n_sim)) {
      sigma <- sqrt(.smf_inv_gamma(1L, prior$shape, prior$rate))
      beta <- prior$mean + stats::rnorm(2L) * prior$beta_sd * sigma
      y <- as.numeric(X %*% beta) + stats::rnorm(n, sd = sigma)
      d <- .smf_conjugate_draws_xy(X, y, prior, ndraws, seed = NULL)
      truth <- c(beta, sigma)
      for (j in 1:3) ranks[s, j] <- sum(d[, j] < truth[j])
    }
    ranks
  }
  ranks <- smf_with_seed(seed, run())
  bins <- 10L
  summary <- do.call(rbind, lapply(colnames(ranks), function(v) {
    b <- cut(ranks[, v], breaks = seq(-0.5, ndraws + 0.5, length.out = bins + 1L),
             labels = FALSE, include.lowest = TRUE)
    counts <- tabulate(b, nbins = bins)
    chi <- sum((counts - n_sim / bins)^2 / (n_sim / bins))
    data.frame(variable = v, n_sim = n_sim, ndraws = ndraws,
      mean_rank = mean(ranks[, v]), expected_rank = ndraws / 2,
      chisq = chi, df = bins - 1L,
      uniformity_p = stats::pchisq(chi, bins - 1L, lower.tail = FALSE),
      stringsAsFactors = FALSE)
  }))
  rownames(summary) <- NULL
  warnings <- list()
  if (any(summary$uniformity_p < 0.01))
    warnings[[1L]] <- smf_warning_record("SBC_NONUNIFORM_RANKS",
      "SBC ranks depart from uniformity for at least one parameter (chi-square p < 0.01).",
      "high", evidence = list(min_p = min(summary$uniformity_p)),
      suggested_action = "Inspect rank histograms: U-shape = underdispersion; edge peaks = bias/autocorrelation; slope = systematic bias.")
  list(ranks = ranks, summary = summary, warnings = warnings,
    provenance = list(method = "simulation_based_calibration_exact_conjugate",
      prior = "normal_inverse_gamma as declared", cost = paste0(n_sim, " exact refits"),
      note = "Uniform ranks are necessary, not sufficient: absence of failure does not prove correctness."))
}

#' Diagnose PSIS-LOO Pareto-k values
#'
#' Bands: k <= 0.5 OK, 0.5 < k <= 0.7 attention, k > 0.7 critical. The
#' recommendation (moment matching or exact K-fold) is reported, never
#' applied automatically: switching method changes cost and estimand and is
#' an explicit user decision.
#' @param x A loo object, a BayesFitResult (requires package loo), or a
#'   numeric vector of Pareto-k values.
#' @return A list with band counts, max k, warnings and recommendation.
#' @export
smf_bayes_loo_diagnose <- function(x) {
  k <- NULL
  if (is.numeric(x)) k <- as.numeric(x)
  else if (S7::S7_inherits(x, BayesFitResult)) {
    lo <- smf_bayes_loo(x); k <- as.numeric(lo$diagnostics$pareto_k)
  }
  else if (is.list(x) && !is.null(x$diagnostics$pareto_k)) k <- as.numeric(x$diagnostics$pareto_k)
  if (is.null(k) || !length(k) || any(!is.finite(k)))
    cli::cli_abort("{.arg x} must supply finite Pareto-k values (loo object, BayesFitResult, or numeric vector).")
  bands <- data.frame(
    band = c("ok_k_le_0.5", "attention_0.5_lt_k_le_0.7", "critical_k_gt_0.7"),
    n = c(sum(k <= 0.5), sum(k > 0.5 & k <= 0.7), sum(k > 0.7)),
    stringsAsFactors = FALSE)
  bands$proportion <- bands$n / length(k)
  warnings <- list()
  if (bands$n[3L] > 0L)
    warnings[[length(warnings) + 1L]] <- smf_warning_record("PSIS_PARETO_K_CRITICAL",
      "Some Pareto-k values exceed 0.7: PSIS-LOO estimates for those observations are unreliable.",
      "high", evidence = list(n_critical = bands$n[3L], max_k = max(k)),
      suggested_action = "Use moment matching or exact K-fold cross-validation explicitly; sciModelFlowR does not switch method automatically.")
  else if (bands$n[2L] > 0L)
    warnings[[length(warnings) + 1L]] <- smf_warning_record("PSIS_PARETO_K_ATTENTION",
      "Some Pareto-k values are between 0.5 and 0.7: interpret PSIS-LOO with caution.",
      "warning", evidence = list(n_attention = bands$n[2L], max_k = max(k)))
  list(bands = bands, max_k = max(k), n = length(k), warnings = warnings,
    recommendation = if (bands$n[3L] > 0L) "moment_matching_or_exact_kfold_explicit_opt_in"
      else if (bands$n[2L] > 0L) "interpret_with_caution" else "psis_loo_acceptable_by_pareto_k")
}

#' CORP reliability decomposition of the Brier score
#'
#' Isotonic (PAV) recalibration reliability diagram data with the
#' Dimitriadis-Gneiting-Jordan decomposition Brier = MCB - DSC + UNC
#' (miscalibration, discrimination, uncertainty), without arbitrary bins.
#' Binary input uses the positive class; multiclass input is decomposed
#' one-vs-rest per class and macro-averaged, with the renormalization
#' caveat declared (one-vs-all recalibrated probabilities need not sum to
#' one and must be re-evaluated with a strictly proper rule before the
#' calibrator is validated). Native implementation; package
#' reliabilitydiag remains an optional Suggests backend, not substituted.
#' @param truth Observed labels.
#' @param probabilities Class-probability matrix with named columns.
#' @param positive_label Positive class for binary input.
#' @return A list with `decomposition`, `reliability` (isotonic blocks),
#'   `warnings` and `note`.
#' @export
smf_calibration_corp <- function(truth, probabilities, positive_label = NULL) {
  prob <- as.matrix(probabilities); .smf_validate_prob_matrix(prob, truth)
  if (nrow(prob) != length(truth)) cli::cli_abort("Probability rows ({nrow(prob)}) must match truth length ({length(truth)}); recycling is not allowed.")
  truth <- factor(truth, levels = colnames(prob))
  one <- function(cls) {
    p <- prob[, cls]; y <- as.integer(truth == cls)
    o <- order(p); iso <- stats::isoreg(p[o], y[o])
    p_iso <- numeric(length(p)); p_iso[o] <- iso$yf
    unc <- mean(y) * (1 - mean(y))
    dsc <- mean((p_iso - mean(y))^2)
    brier <- mean((y - p)^2)
    # MCB is the Brier-score improvement from isotonic recalibration
    # (Dimitriadis et al.), not merely mean((p - p_iso)^2): only the
    # difference makes Brier = MCB - DSC + UNC exact in sample.
    mcb <- brier - mean((y - p_iso)^2)
    blocks <- do.call(rbind, lapply(split(seq_along(p), p_iso), function(i)
      data.frame(class = cls, recalibrated = p_iso[i[1L]], n = length(i),
        mean_probability = mean(p[i]), observed_frequency = mean(y[i]),
        stringsAsFactors = FALSE)))
    list(decomp = data.frame(class = cls, brier = brier, mcb = mcb, dsc = dsc,
        unc = unc, identity_residual = brier - (mcb - dsc + unc),
        stringsAsFactors = FALSE),
      blocks = blocks)
  }
  classes <- if (ncol(prob) == 2L) positive_label %||% colnames(prob)[2L] else colnames(prob)
  parts <- lapply(classes, one)
  decomp <- do.call(rbind, lapply(parts, `[[`, "decomp")); rownames(decomp) <- NULL
  rel <- do.call(rbind, lapply(parts, `[[`, "blocks")); rownames(rel) <- NULL
  warnings <- list()
  if (ncol(prob) > 2L)
    warnings[[1L]] <- smf_warning_record("CALIBRATION_OVR_RENORMALIZATION",
      "One-vs-rest recalibrated probabilities need not sum to one; renormalizing them changes the forecast and must be re-evaluated with a strictly proper scoring rule before validating the calibrator.",
      "warning", evidence = list(n_classes = ncol(prob)))
  list(decomposition = decomp, reliability = rel, warnings = warnings,
    macro = if (nrow(decomp) > 1L) colMeans(decomp[, c("brier", "mcb", "dsc", "unc")]) else NULL,
    note = "Brier = MCB - DSC + UNC under isotonic recalibration (CORP); lower MCB is better calibrated, higher DSC is more discriminating.")
}

#' Jackknife+ conformal intervals from leave-one-out predictions
#'
#' Barber et al. jackknife+ : with leave-one-out predictions `loo_prediction`
#' on the calibration/training rows and the matrix `loo_new_prediction`
#' (one row per left-out model, one column per new point) of predictions from
#' each leave-one-out model, intervals are empirical quantiles of
#' `mu_{-i}(x) -/+ R_i`, `R_i = |y_i - mu_{-i}(x_i)|`. Marginal coverage is
#' at least `1 - 2 * alpha` in the worst case and approximately `level`
#' under stability; the guarantee is labelled as such, not as exact
#' split-conformal coverage.
#' @param truth Observed outcomes for the leave-one-out rows.
#' @param loo_prediction Leave-one-out prediction for each row.
#' @param loo_new_prediction Matrix (rows = left-out models, columns = new
#'   points) of predictions for new points.
#' @param level Nominal level.
#' @return A data frame of intervals.
#' @export
smf_conformal_jackknife_plus <- function(truth, loo_prediction,
                                         loo_new_prediction, level = 0.95) {
  y <- as.numeric(truth); mu <- as.numeric(loo_prediction)
  M <- as.matrix(loo_new_prediction)
  if (length(y) != length(mu) || nrow(M) != length(y))
    cli::cli_abort("truth, loo_prediction and rows of loo_new_prediction must align.")
  if (length(y) < 5L) cli::cli_abort("Jackknife+ needs at least five leave-one-out rows.")
  if (length(level) != 1L || !is.finite(level) || level <= 0 || level >= 1) cli::cli_abort("{.arg level} must lie in (0, 1).")
  if (any(!is.finite(y)) || any(!is.finite(mu)) || any(!is.finite(M)))
    cli::cli_abort("truth, loo_prediction and loo_new_prediction must all be finite; NA/Inf rows are not silently dropped.")
  R <- abs(y - mu); alpha <- 1 - level; n <- length(y)
  lo_vals <- M - R; hi_vals <- M + R
  k_lo <- max(1L, ceiling((n + 1) * alpha)); k_hi <- min(n, ceiling((n + 1) * (1 - alpha)))
  lower <- apply(lo_vals, 2L, function(z) sort(z)[k_lo])
  upper <- apply(hi_vals, 2L, function(z) sort(z)[k_hi])
  out <- data.frame(.pred = colMeans(M), .pred_lower = lower, .pred_upper = upper,
    interval_type = "conformal_jackknife_plus", level = level, row.names = NULL)
  attr(out, "smf_guarantee") <-
    "Jackknife+ marginal coverage >= 1 - 2*alpha worst case, approximately level under stability; not exact split-conformal coverage."
  out
}

#' Simulate split-conformal coverage under a declared DGP
#'
#' Known-truth verification: linear Gaussian DGP, model fitted on training
#' rows only, split-conformal calibration on separate rows, coverage on
#' untouched test rows. Reports empirical coverage with Monte Carlo SE and
#' flags undercoverage beyond simulation noise. Simulation evidence under
#' this DGP only; it does not certify coverage under dependence or shift.
#' @param reps Simulation repetitions.
#' @param n_train,n_cal,n_test Row counts per split.
#' @param level Nominal conformal level.
#' @param seed Seed; caller RNG state is preserved.
#' @return A one-row data frame with coverage, MCSE and flag.
#' @export
smf_conformal_coverage_simulation <- function(reps = 200L, n_train = 100L,
                                              n_cal = 100L, n_test = 200L,
                                              level = 0.95, seed = 260917L) {
  reps <- as.integer(reps)
  if (reps < 20L) cli::cli_abort("{.arg reps} must be at least 20.")
  run <- function() {
    covered <- 0L; total <- 0L; widths <- numeric(reps); rep_cov <- numeric(reps)
    for (r in seq_len(reps)) {
      mk <- function(n) { x <- stats::rnorm(n); data.frame(x = x, y = 1 + 2 * x + stats::rnorm(n)) }
      tr <- mk(n_train); cal <- mk(n_cal); te <- mk(n_test)
      fit <- stats::lm(y ~ x, data = tr)
      obj <- smf_conformal_fit(cal$y, as.numeric(stats::predict(fit, cal)),
        spec = smf_conformal_spec(method = "split", level = level))
      pred <- smf_conformal_predict(obj, prediction = as.numeric(stats::predict(fit, te)))
      rc <- mean(te$y >= pred$.pred_lower & te$y <= pred$.pred_upper)
      rep_cov[r] <- rc
      covered <- covered + sum(te$y >= pred$.pred_lower & te$y <= pred$.pred_upper)
      total <- total + n_test; widths[r] <- mean(pred$.pred_upper - pred$.pred_lower)
    }
    list(coverage = covered / total, mean_width = mean(widths), total = total,
         rep_coverage = rep_cov)
  }
  res <- smf_with_seed(seed, run())
  # MCSE across repetitions: test points within a rep share one calibration
  # quantile, so a pooled binomial MCSE would understate uncertainty.
  mcse <- stats::sd(res$rep_coverage) / sqrt(reps)
  data.frame(method = "split_conformal", level = level, reps = reps,
    coverage = res$coverage, mcse = mcse, mean_width = res$mean_width,
    undercoverage_flag = res$coverage < level - 2 * mcse,
    dgp = "linear_gaussian_iid", stringsAsFactors = FALSE)
}

#' Applicability-domain diagnostic for new points
#'
#' Distance from each new point to its nearest training point in
#' training-standardized predictor space, compared with the leave-one-out
#' nearest-neighbour distances inside training. Points beyond the declared
#' quantile are flagged outside the applicability domain. This is a native
#' distance diagnostic, not the CAST area-of-applicability (DI) method;
#' flagged predictions are signalled, never silently removed.
#' @param train Training predictor data frame/matrix (numeric).
#' @param new_data New predictor data frame/matrix with the same columns.
#' @param threshold_quantile Quantile of training LOO distances used as cut.
#' @return A data frame, one row per new point.
#' @export
smf_applicability_domain <- function(train, new_data, threshold_quantile = 0.95) {
  X <- as.matrix(train); Z <- as.matrix(new_data)
  if (!is.numeric(X) || !is.numeric(Z)) cli::cli_abort("Predictors must be numeric.")
  if (!identical(colnames(X), colnames(Z))) cli::cli_abort("train and new_data must have identical columns.")
  if (nrow(X) < 3L) cli::cli_abort("At least three training rows are required.")
  if (any(!is.finite(X)) || any(!is.finite(Z))) cli::cli_abort("Predictors must be finite; NA/Inf are not silently propagated.")
  if (length(threshold_quantile) != 1L || !is.finite(threshold_quantile) ||
      threshold_quantile <= 0 || threshold_quantile >= 1)
    cli::cli_abort("{.arg threshold_quantile} must lie in (0, 1).")
  center <- colMeans(X); scale <- apply(X, 2L, stats::sd); scale[scale == 0] <- 1
  Xs <- sweep(sweep(X, 2L, center, "-"), 2L, scale, "/")
  Zs <- sweep(sweep(Z, 2L, center, "-"), 2L, scale, "/")
  d2 <- function(A, B) {
    aa <- rowSums(A^2); bb <- rowSums(B^2)
    sqrt(pmax(outer(aa, bb, "+") - 2 * tcrossprod(A, B), 0))
  }
  Dtr <- d2(Xs, Xs); diag(Dtr) <- Inf
  loo_nn <- apply(Dtr, 1L, min)
  threshold <- as.numeric(stats::quantile(loo_nn, threshold_quantile, names = FALSE, type = 8))
  nn <- apply(d2(Zs, Xs), 1L, min)
  out <- data.frame(row = seq_len(nrow(Z)), nn_distance = nn,
    threshold = threshold, distance_ratio = nn / threshold,
    outside_domain = nn > threshold, row.names = NULL)
  attr(out, "smf_method") <-
    "Native standardized nearest-neighbour applicability diagnostic; not CAST AOA/DI. Flagged points are signalled, never removed."
  out
}

# Specialized tidy/glance for Phase 4 result classes (registered after the
# generic Phase 2 loop because this file collates last).
S7::method(tidy, BayesFitResult) <- function(x, component = NULL, ...) {
  out <- tibble::as_tibble(smf_bayes_effects(x, ...))
  attr(out, "smf_uncertainty") <-
    "Posterior HDI/equal-tailed intervals with ESS/MCSE; ROPE only when declared."
  attr(out, "smf_na_counts") <- vapply(out, function(z) sum(is.na(z)), integer(1))
  out
}
S7::method(glance, BayesFitResult) <- function(x, ...) {
  d <- tryCatch(as.matrix(smf_bayes_draws(x, format = "matrix")), error = function(e) NULL)
  tibble::tibble(result_class = "BayesFitResult", backend = x@backend,
    family = x@family, approximation = x@approximation,
    n_draws = if (is.null(d)) NA_integer_ else nrow(d),
    n_variables = if (is.null(d)) NA_integer_ else ncol(d))
}
S7::method(tidy, BayesianDiagnosticResult) <- function(x, component = NULL, ...) {
  out <- tibble::as_tibble(as.data.frame(x@summary))
  attr(out, "smf_uncertainty") <-
    "MCMC diagnostics as stored; thresholds in glance()/provenance."
  attr(out, "smf_na_counts") <- vapply(out, function(z) sum(is.na(z)), integer(1))
  out
}
S7::method(tidy, ConformalResult) <- function(x, component = NULL, ...) {
  st <- x@state
  out <- tibble::tibble(method = x@spec@method, task = x@task,
    level = x@spec@level, exchangeability = x@spec@exchangeability,
    n_calibration = if (!is.null(st$n)) as.integer(st$n) else NA_integer_,
    qhat = if (!is.null(st$qhat)) as.numeric(st$qhat) else NA_real_,
    guarantee = x@provenance$guarantee %||% NA_character_,
    n_warnings = length(x@warnings))
  attr(out, "smf_uncertainty") <-
    "Conformal guarantee is marginal under the declared exchangeability; not conditional coverage."
  attr(out, "smf_na_counts") <- vapply(out, function(z) sum(is.na(z)), integer(1))
  out
}
S7::method(glance, ConformalResult) <- function(x, ...) tidy(x)
S7::method(tidy, CalibrationResult) <- function(x, component = NULL, ...) {
  tab <- x@diagnostics$table
  out <- if (is.data.frame(tab) && nrow(tab)) tibble::as_tibble(tab)
    else tibble::tibble(method = x@method, n = x@n)
  attr(out, "smf_uncertainty") <-
    "Binned calibration table as stored; see smf_calibration_corp() for bin-free CORP decomposition."
  attr(out, "smf_na_counts") <- vapply(out, function(z) sum(is.na(z)), integer(1))
  out
}
