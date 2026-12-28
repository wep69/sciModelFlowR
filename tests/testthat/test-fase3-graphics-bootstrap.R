test_that("theme, palette and scales are ggplot2 objects", {
  expect_true(inherits(autoplot, "S7_external_generic")) # methods on ggplot2 generic
  expect_true(inherits(theme_smf(), "theme"))
  expect_true(inherits(theme_smf_pub(), "theme"))
  expect_length(smf_palette(), 8L)
  expect_length(smf_palette(3), 3L)
  expect_warning(smf_palette(10), "interpolated")
  expect_true(inherits(scale_colour_smf(), "Scale"))
  expect_true(inherits(scale_fill_smf(discrete = FALSE), "Scale"))
})

test_that("bootstrap autoplot/plot/tidy/diagnostics agree", {
  set.seed(1)
  d <- data.frame(y = rnorm(60, 2, 1))
  bs <- smf_bootstrap_spec("case", n_resamples = 300, interval = "percentile", seed = 42L)
  out <- smf_bootstrap(d, bs, function(z) c(mean = mean(z$y)))
  td <- tidy(out)
  expect_equal(nrow(td), 1L)
  expect_true(all(c("estimate", "boot_se", "mcse_mean", "lower", "upper",
                    "interval_method", "B_success", "B_failed") %in% names(td)))
  expect_equal(td$lower, out@interval["mean", "lower"])
  expect_equal(nrow(tidy(out, component = "estimates")), 300L)
  expect_equal(glance(out)$B_success, 300L)
  diag <- smf_bootstrap_diagnostics(out)
  expect_equal(diag$mcse_mean, td$mcse_mean)
  for (tp in c("distribution", "estimate", "stability")) {
    p <- autoplot(out, type = tp)
    expect_true(ggplot2::is_ggplot(p))
    expect_true(nzchar(attr(p, "smf_alt_text")))
    expect_match(attr(p, "smf_uncertainty"), "Bootstrap")
    expect_true(nzchar(ggplot2::ggplot_build(p)$plot$labels$caption))
  }
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)
  p <- plot(out, type = "estimate")
  expect_true(ggplot2::is_ggplot(p))
})

test_that("BCa small-B fallback is declared, not silent", {
  set.seed(2)
  d <- data.frame(y = rnorm(40))
  bs <- smf_bootstrap_spec("case", n_resamples = 80, interval = "bca", seed = 7L)
  out <- smf_bootstrap(d, bs, function(z) c(mean = mean(z$y)))
  expect_equal(unname(attr(out@interval, "effective_method")), "percentile")
  codes <- vapply(out@meta@warnings, function(w) w@code, character(1))
  expect_true("BOOTSTRAP_BCA_FALLBACK" %in% codes)
  expect_equal(tidy(out)$interval_method, "percentile")
  expect_equal(tidy(out)$requested_interval, "bca")
})

test_that("bootstrap failures are counted in diagnostics", {
  d <- data.frame(y = 1:30)
  stat <- function(z) {
    if (sum(z$y == 1L) == 0L) stop("rare unit omitted")
    c(mean = mean(z$y))
  }
  bs <- smf_bootstrap_spec("case", n_resamples = 100, seed = 11L)
  out <- smf_bootstrap(d, bs, stat)
  expect_gt(out@failed, 0L)
  diag <- smf_bootstrap_diagnostics(out)
  expect_equal(diag$B_attempted, 100L)
  expect_equal(diag$failure_rate, out@failed / 100)
  expect_true(any(grepl("failed", attr(diag, "smf_guidance"))))
})

test_that(".632+ and Nogueira calculations are exact on known cases", {
  z <- smf_bootstrap_632(0.10, 0.20, 0.50, method = "632plus")
  expect_equal(z$relative_overfitting, 0.25)
  expect_equal(z$weight_oob, 0.632 / (1 - 0.368 * 0.25))
  expect_equal(z$estimate, (1 - z$weight_oob) * 0.10 + z$weight_oob * 0.20)
  expect_error(smf_bootstrap_632(0.1, 0.2, method = "632plus"))
  same <- matrix(rep(c(1, 0, 1, 0), 5), nrow = 5, byrow = TRUE)
  expect_equal(smf_selection_stability(same)$stability_nogueira, 1)
  expect_error(smf_selection_stability(matrix(c(1, 2, 0, 1), 2)))
})

test_that("coverage simulation counts attempted denominator and MCSE", {
  spec <- smf_bootstrap_spec("case", n_resamples = 100, interval = "percentile", seed = 1L)
  out <- smf_bootstrap_coverage(
    simulate = function(i) data.frame(y = rnorm(40, mean = 1, sd = 1)),
    statistic = function(z) c(mean = mean(z$y)),
    truth = c(mean = 1), spec = spec, n_sim = 12L, seed = 99L)
  expect_equal(out$n_attempted, 12L)
  expect_true(out$coverage_attempted >= 0 && out$coverage_attempted <= 1)
  expect_equal(out$mcse, sqrt(out$coverage_attempted * (1 - out$coverage_attempted) / 12))
  expect_true(is.logical(out$undercoverage_flag))
})

test_that("experiment autoplot types and generic fallback work", {
  d <- smf_load_dataset("gold_linear_regression")
  spec <- smf_experiment_spec(
    task = smf_task_spec("regression", "yield"),
    data = smf_data_spec("yield", c("nitrogen", "rainfall", "soil_n"), id_column = "obs_id"),
    design = smf_design_spec(id_column = "obs_id"),
    preprocessing = smf_preprocess_spec("median", center = TRUE, scale = TRUE),
    resampling = smf_resampling_spec("holdout", train_prop = .8, seed = 260915L),
    model = smf_model_spec("linear_regression", "stats"),
    metrics = list(smf_metric_spec("rmse"), smf_metric_spec("mae")),
    reproducibility = smf_reproducibility_spec(260915L))
  r <- smf_fit_experiment(spec, d)
  for (tp in c("auto", "observed_predicted", "residuals", "metrics")) {
    p <- autoplot(r, type = tp)
    expect_true(ggplot2::is_ggplot(p))
    expect_true(nzchar(attr(p, "smf_alt_text")))
    expect_match(ggplot2::ggplot_build(p)$plot$labels$caption, "not causal")
  }
  p2 <- smf_publication_plot(r, "residuals")
  expect_true(ggplot2::is_ggplot(p2))
  expect_true(nzchar(attr(p2, "smf_alt_text")))
})
