# Phase 4: Bayesian effects/sensitivity/SBC, CORP, conformal jackknife+,
# coverage simulation, applicability domain, diagnostic bands.
set.seed(7)
dat4 <- data.frame(x = rnorm(80))
dat4$y <- 1 + 2 * dat4$x + rnorm(80)
fit4 <- smf_bayes_fit(y ~ x, dat4,
  bayesian = smf_bayesian_spec(draws = 4000L, seed = 42L))

test_that("effects: HDI/ETI/pd/ESS/MCSE and declared-only ROPE", {
  eff <- smf_bayes_effects(fit4)
  expect_true(all(c("variable", "median", "hdi95_lo", "hdi95_hi",
                    "eti89_lo", "pd", "ess", "mcse_mean", "pct_rope") %in% names(eff)))
  expect_true(all(is.na(eff$pct_rope)))
  expect_true(all(eff$rope_decision == "not_declared"))
  expect_match(attr(eff, "smf_rope"), "not declared")
  slope <- eff[eff$variable == "x", ]
  expect_true(slope$hdi95_lo < 2 && slope$hdi95_hi > 2)
  expect_true(slope$pd > 0.99)
  expect_true(slope$ess > 1000 && slope$mcse_mean > 0)
  eff_r <- smf_bayes_effects(fit4, rope = c(-0.1, 0.1))
  expect_true(eff_r$pct_rope[eff_r$variable == "x"] < 1)
  expect_equal(eff_r$rope_decision[eff_r$variable == "x"],
               "reject_hdi_outside_rope")
  expect_error(smf_bayes_effects(fit4, rope = c(1, -1)))
})

test_that("bayes R2 is a distribution in [0,1]", {
  r2 <- smf_bayes_r2(fit4)
  expect_true(r2$median > 0.5 && r2$median < 1)
  expect_true(r2$hdi95_lo <= r2$median && r2$median <= r2$hdi95_hi)
})

test_that("prior sensitivity refits and flags only beyond threshold", {
  sens <- smf_bayes_prior_sensitivity(fit4, scale_factors = c(0.5, 2),
                                      ndraws = 2000L)
  expect_equal(nrow(sens), 2L * 2L * 3L) # 2 components x 2 factors x 3 vars
  expect_true(all(is.finite(sens$median_shift_sd)))
  expect_match(attr(sens, "smf_method"), "not priorsense")
  # Strong prior pulled to zero must move the slope materially.
  fit_strong <- smf_bayes_fit(y ~ x, dat4, bayesian = smf_bayesian_spec(
    draws = 2000L, seed = 1L,
    priors = list(beta_mean = c(0, 0), beta_sd = c(0.05, 0.05))))
  sens2 <- smf_bayes_prior_sensitivity(fit_strong, scale_factors = 20,
                                       ndraws = 2000L)
  expect_true(any(sens2$flagged))
})

test_that("SBC ranks are uniform for the exact conjugate backend", {
  sbc <- smf_bayes_sbc(n_sim = 100L, n = 40L, ndraws = 99L, seed = 11L)
  expect_equal(dim(sbc$ranks), c(100L, 3L))
  expect_true(all(sbc$ranks >= 0 & sbc$ranks <= 99))
  expect_true(all(sbc$summary$uniformity_p > 0.001))
  expect_match(sbc$provenance$note, "not sufficient")
})

test_that("diagnostic bands: rhat critical, chains, treedepth, ebfmi, pareto", {
  sm <- data.frame(variable = "a", rhat = 1.2, ess_bulk = 100, ess_tail = 100)
  w <- smf_bayes_diagnostic_flags(sm, n_chains = 2L, treedepth_saturated = 3L,
                                  ebfmi = 0.2, pareto_k = c(0.2, 0.9))
  codes <- vapply(w, function(z) z@code, character(1))
  expect_true(all(c("MCMC_RHAT_CRITICAL", "MCMC_FEW_CHAINS",
                    "MCMC_TREEDEPTH_SATURATED", "MCMC_EBFMI_LOW",
                    "PSIS_PARETO_K_CRITICAL", "MCMC_ESS_LOW") %in% codes))
  ok <- smf_bayes_diagnostic_flags(
    data.frame(variable = "a", rhat = 1.0, ess_bulk = 2000, ess_tail = 2000))
  expect_length(ok, 0L)
})

test_that("loo diagnose bands without automatic switching", {
  d <- smf_bayes_loo_diagnose(c(rep(0.2, 90), rep(0.6, 8), rep(0.9, 2)))
  expect_equal(d$bands$n, c(90L, 8L, 2L))
  expect_match(d$recommendation, "opt_in")
  d0 <- smf_bayes_loo_diagnose(rep(0.1, 50))
  expect_length(d0$warnings, 0L)
})

test_that("pp_check declares support and extra statistics", {
  pp <- smf_bayes_pp_check(fit4, dat4, dat4$y, ndraws = 200L,
                           statistics = c("mean", "sd", "proportion_zero"))
  expect_equal(nrow(pp), 3L)
  expect_equal(attr(pp, "smf_support"), "continuous")
})

test_that("CORP decomposition identity and multiclass warning", {
  set.seed(3); n <- 500
  p1 <- plogis(rnorm(n)); y <- ifelse(runif(n) < p1, "b", "a")
  prob <- cbind(a = 1 - p1, b = p1)
  corp <- smf_calibration_corp(y, prob)
  d <- corp$decomposition
  expect_true(abs(d$identity_residual) < 1e-8)
  expect_true(d$mcb >= 0 && d$dsc >= 0 && d$unc > 0)
  expect_true(nrow(corp$reliability) >= 1L)
  prob3 <- cbind(a = 0.5, b = 0.3, c = 0.2)[rep(1, 30), ]
  corp3 <- smf_calibration_corp(rep(c("a", "b", "c"), 10), prob3)
  expect_equal(nrow(corp3$decomposition), 3L)
  expect_true(any(vapply(corp3$warnings, function(z) z@code, "") ==
                  "CALIBRATION_OVR_RENORMALIZATION"))
})

test_that("isotonic multiclass renormalization is signalled", {
  set.seed(4); n <- 300
  raw <- matrix(runif(n * 3), n, 3); raw <- raw / rowSums(raw)
  colnames(raw) <- c("a", "b", "c")
  truth <- sample(c("a", "b", "c"), n, replace = TRUE)
  cal <- smf_calibrate(truth, raw, spec = smf_calibration_spec("isotonic"))
  expect_warning(out <- smf_apply_calibration(cal, raw),
                 class = "smf_calibration_ovr_renormalization")
  expect_true(all(abs(rowSums(out) - 1) < 1e-8))
})

test_that("jackknife+ intervals and guarantee label", {
  set.seed(5); n <- 60; x <- rnorm(n); y <- 1 + x + rnorm(n)
  loo_pred <- sapply(seq_len(n), function(i)
    predict(lm(y ~ x, data = data.frame(x = x[-i], y = y[-i])),
            newdata = data.frame(x = x[i])))
  x_new <- c(-1, 0, 1)
  M <- t(sapply(seq_len(n), function(i)
    predict(lm(y ~ x, data = data.frame(x = x[-i], y = y[-i])),
            newdata = data.frame(x = x_new))))
  jk <- smf_conformal_jackknife_plus(y, loo_pred, M, level = 0.9)
  expect_equal(nrow(jk), 3L)
  expect_true(all(jk$.pred_lower < jk$.pred_upper))
  expect_match(attr(jk, "smf_guarantee"), "1 - 2\\*alpha")
})

test_that("conformal coverage MCSE, group diagnosis and simulation", {
  set.seed(6)
  cal_y <- rnorm(100); obj <- smf_conformal_fit(cal_y, rep(0, 100),
    spec = smf_conformal_spec(method = "split", level = 0.9))
  pred <- smf_conformal_predict(obj, prediction = rep(0, 50))
  cv <- smf_conformal_coverage(rnorm(50), pred)
  expect_true(all(c("mcse_observed", "coverage_ci_lo", "coverage_ci_hi") %in% names(cv)))
  diag <- smf_conformal_diagnose(obj, rnorm(50), pred,
                                 group = rep(c("g1", "g2"), each = 25))
  expect_equal(nrow(diag$by_group), 2L)
  sim <- smf_conformal_coverage_simulation(reps = 50L, seed = 9L)
  expect_true(sim$coverage > 0.9 && sim$coverage <= 1)
  expect_false(sim$undercoverage_flag)
})

test_that("applicability domain flags far points only", {
  set.seed(8)
  train <- data.frame(a = rnorm(100), b = rnorm(100))
  aoa <- smf_applicability_domain(train,
    data.frame(a = c(0, 10), b = c(0, 10)))
  expect_false(aoa$outside_domain[1])
  expect_true(aoa$outside_domain[2])
  expect_match(attr(aoa, "smf_method"), "not CAST")
})

test_that("tidy/glance specialized for bayes and conformal results", {
  td <- tidy(fit4)
  expect_true("hdi95_lo" %in% names(td))
  gl <- glance(fit4)
  expect_equal(gl$backend, "conjugate_gaussian")
  obj <- smf_conformal_fit(rnorm(50), rep(0, 50))
  tc <- tidy(obj)
  expect_equal(tc$method, "split")
  expect_match(attr(tc, "smf_uncertainty"), "marginal")
})

test_that("blind-verification regressions: fail-closed validation", {
  # Unknown/typo prior keys error instead of silently using defaults.
  expect_error(smf_bayes_fit(y ~ x, dat4, bayesian = smf_bayesian_spec(
    priors = list(sigma_shap = 1000))), "Unknown conjugate prior")
  expect_error(smf_bayes_sbc(n_sim = 20L, priors = list(beta_sdd = 0.01)),
               "Unknown conjugate prior")
  # Missing diagnostics are flagged, not clean.
  w <- smf_bayes_diagnostic_flags(data.frame(variable = "a", rhat = NA_real_,
                                             ess_bulk = NA_real_, ess_tail = 10))
  expect_true("MCMC_DIAGNOSTICS_UNAVAILABLE" %in%
              vapply(w, function(z) z@code, character(1)))
  w2 <- smf_bayes_diagnostic_flags(data.frame(variable = "a"))
  expect_true(length(w2) >= 1L)
  # CORP row mismatch errors instead of recycling to negative MCB.
  expect_error(smf_calibration_corp(rep(c("a", "b"), 50),
    matrix(c(0.8, 0.2), nrow = 1, dimnames = list(NULL, c("a", "b")))),
    "recycling is not allowed")
  # Jackknife+ NA/Inf error.
  expect_error(smf_conformal_jackknife_plus(c(1, 2, 3, 4, NA), 1:5,
    matrix(1, 5, 1)), "finite")
  # R2 probs validated; ROPE unknown variable errors.
  expect_error(smf_bayes_r2(fit4, probs = 1.5), "probs")
  expect_error(smf_bayes_effects(fit4, rope = list(zzz = c(-1, 1))),
               "unknown variable")
  # Sensitivity flags pure width changes and sondes sigma prior.
  fit_w <- smf_bayes_fit(y ~ x, dat4, bayesian = smf_bayesian_spec(
    draws = 2000L, seed = 2L, priors = list(beta_sd = c(0.05, 0.05))))
  sens <- smf_bayes_prior_sensitivity(fit_w, scale_factors = 0.1, ndraws = 2000L)
  expect_true(all(c("beta_sd", "sigma_rate") %in% sens$prior_component))
  expect_true(any(sens$width_flag))
  # AOA NA errors; coverage lower>upper errors; group NA errors.
  expect_error(smf_applicability_domain(data.frame(a = 1:5),
    data.frame(a = NA_real_)), "finite")
  expect_error(smf_conformal_coverage(1:3,
    data.frame(.pred_lower = c(2, 2, 2), .pred_upper = c(1, 1, 1))),
    "lower <= upper")
})
