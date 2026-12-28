# Fase 1 regression tests: B5 (comparable tuning selection), B6
# (multinomial calibration), B8 (benchmark repetitions / CI), A1 (grid
# budget below grid size; random search below budget).

.fase1_reference <- function(n_splits = 3L) {
  d <- smf_load_dataset("gold_linear_regression")
  task <- smf_task_spec("regression", "yield")
  ds <- smf_data_spec("yield", c("nitrogen", "rainfall", "soil_n"), id_column = "obs_id")
  design <- smf_design_spec(id_column = "obs_id")
  rs <- smf_resampling_spec("kfold", n_splits = n_splits, seed = 440)
  spec <- smf_experiment_spec(task, ds, design = design, resampling = rs,
    model = smf_model_spec("lm", "stats"),
    metrics = list(smf_metric_spec("rmse", "minimize")))
  list(d = d, spec = spec, rs = rs, design = design, task = task)
}

test_that("B5: finalize selects only among comparable archive rows", {
  obj <- list(smf_metric_spec("rmse", "minimize"))
  tuning <- smf_tuning_spec("racing", budget = 2, objectives = obj)
  space <- smf_search_space(dummy = smf_param_dbl(0, 1))
  dummy_rs <- ResampleCollection(method = "objective", splits = list(), seed = 1L,
    source_spec = NULL, design = NULL, manifest_hash = "h", diagnostics = list(), nested = list())
  # Racing-like archive: the global minimum is a single-fold row and an
  # eliminated aggregate over fewer folds; neither is comparable to the
  # survivor aggregate over all folds.
  archive <- data.frame(
    trial = 1:4, dummy = c(0.1, 0.1, 0.2, 0.2),
    rmse = c(0.50, 1.10, 0.80, 1.00),
    stage = c(1L, NA_integer_, NA_integer_, NA_integer_),
    n_folds = c(1L, 5L, 2L, 5L),
    status = c("active", "survivor", "eliminated", "survivor"),
    stringsAsFactors = FALSE)
  z <- .smf_finalize_tuning(tuning, space, archive, obj, dummy_rs)
  expect_equal(z@selected$rmse, 1.00)
  expect_equal(z@selected$n_folds, 5L)
  expect_equal(sum(z@archive$selection_eligible), 2L)
  expect_equal(z@provenance$selection_basis$max_n_folds, 5L)
  expect_true(any(vapply(z@warnings, function(w) w@code, character(1)) ==
                    "TUNING_SELECTION_COMPARABLE_ONLY"))
  # Halving-like archive: the minimum sits at the minimum resource.
  archive2 <- data.frame(
    trial = 1:3, dummy = c(0.1, 0.2, 0.3), rmse = c(0.40, 0.90, 1.00),
    stage = 1:3, bracket = 1L, resource_value = c(10, 30, 90),
    n_folds = 5L, stringsAsFactors = FALSE)
  z2 <- .smf_finalize_tuning(smf_tuning_spec("successive_halving", 3, objectives = obj),
                             space, archive2, obj, dummy_rs)
  expect_equal(z2@selected$resource_value, 90)
  expect_equal(z2@selected$rmse, 1.00)
  expect_equal(z2@provenance$selection_basis$max_resource_value, 90)
})

test_that("B5: racing survivor is evaluated on all folds; halving reaches max resource", {
  x <- .fase1_reference(n_splits = 5L)
  obj <- list(smf_metric_spec("rmse", "minimize"))
  race <- smf_tune(x$spec, x$d, smf_search_space(dummy = smf_param_dbl(0, 1)),
    smf_tuning_spec("racing", budget = 3, inner_resampling = x$rs,
                    objectives = obj, seed = 441, parameters = list(min_folds = 2)))
  expect_equal(race@selected$n_folds, 5L)
  expect_true(all(race@archive$n_folds[race@archive$selection_eligible] == 5L))
  full <- smf_resample_experiment(x$spec, x$d, smf_make_resampler(x$d, x$rs, x$design, x$task))
  expect_equal(race@selected$rmse, mean(full@metrics$value))
  spr <- smf_search_space(
    dummy_resource = smf_param_int(values = c(10L, 30L, 90L), resource = TRUE),
    dummy = smf_param_dbl(0, 1))
  sh <- smf_tune(x$spec, x$d, spr,
    smf_tuning_spec("successive_halving", budget = 3, inner_resampling = x$rs,
                    objectives = obj, seed = 443,
                    parameters = list(resource_param = "dummy_resource",
                                      min_resource = 10, max_resource = 90, eta = 3)))
  expect_equal(sh@selected$resource_value, 90)
  expect_true(all(sh@archive$resource_value[sh@archive$selection_eligible] == 90))
})

test_that("B6: multinomial calibration works for multiclass and binary", {
  skip_if_not_installed("nnet")
  set.seed(42); n <- 4000
  eta <- cbind(rnorm(n), rnorm(n), 0)
  pr <- exp(eta) / rowSums(exp(eta)); colnames(pr) <- c("a", "b", "c")
  y <- factor(apply(pr, 1, function(p) sample(c("a", "b", "c"), 1, prob = p)),
              levels = c("a", "b", "c"))
  p_over <- pr^2 / rowSums(pr^2)  # known overconfidence
  cal <- smf_calibrate(y, p_over, smf_calibration_spec("multinomial"))
  out <- smf_apply_calibration(cal, p_over)
  expect_equal(dim(out), c(n, 3L))
  expect_true(all(abs(rowSums(out) - 1) < 1e-8))
  log_loss <- function(p) -mean(log(p[cbind(seq_len(n), match(y, colnames(p)))]))
  expect_lt(log_loss(out), log_loss(p_over))
  expect_equal(dim(smf_apply_calibration(cal, p_over[1, , drop = FALSE])), c(1L, 3L))
  # Binary: P(yes) must be recovered, not flipped.
  set.seed(1); lp <- rnorm(n); pb <- plogis(lp)
  yb <- factor(ifelse(runif(n) < pb, "yes", "no"), levels = c("no", "yes"))
  pbo <- cbind(no = 1 - plogis(2 * lp), yes = plogis(2 * lp))
  outb <- smf_apply_calibration(
    smf_calibrate(yb, pbo, smf_calibration_spec("multinomial")), pbo)
  expect_equal(dim(outb), c(n, 2L))
  expect_gt(cor(outb[, "yes"], pb), 0.99)
  expect_lt(mean(abs(outb[, "yes"] - pb)), 0.03)
})

test_that("B8: identical repetitions do not inflate n or narrow the CI", {
  x <- .fase1_reference()
  mk <- function(reps) smf_benchmark_spec(
    candidates = list(a = smf_model_spec("lm", "stats"),
                      b = smf_model_spec("lm", "stats", parameters = list(dummy = 1))),
    metrics = list(smf_metric_spec("rmse", "minimize")),
    resampling = x$rs, repetitions = reps)
  coll <- smf_make_resampler(x$d, x$rs, x$design, x$task)
  b1 <- smf_benchmark(x$spec, x$d, mk(1L), resamples = coll)
  warns <- capture_warnings(b5 <- smf_benchmark(x$spec, x$d, mk(5L), resamples = coll))
  expect_true(any(grepl("reuses the same splits", warns)))
  expect_true(any(grepl("collapsed", warns)))
  expect_equal(b5@summary$upper - b5@summary$lower,
               b1@summary$upper - b1@summary$lower)
  expect_equal(b5@summary$n, b1@summary$n)
  expect_true(all(b5@summary$n_repetitions == 1L))
  codes <- vapply(b5@warnings, function(w) w@code, character(1))
  expect_true(all(c("BENCHMARK_REPETITIONS_SHARE_RESAMPLES",
                    "BENCHMARK_DUPLICATE_REPETITIONS_COLLAPSED") %in% codes))
  # Without supplied resamples, repetitions regenerate fresh splits and the
  # CI is based on repetition means.
  b5r <- smf_benchmark(x$spec, x$d, mk(5L))
  expect_equal(length(unique(b5r@provenance$resampling_hashes)), 5L)
  expect_true(all(b5r@summary$ci_basis == "repetition_means"))
  expect_true(all(b5r@summary$n == 5L))
  expect_true(all(b5r@summary$n_repetitions == 5L))
})

test_that("A1: grid budget below grid size samples across the grid with a warning", {
  sp <- smf_search_space(a = smf_param_int(values = 0:3),
                         b = smf_param_int(values = c(10, 20, 30)))
  obj <- list(smf_metric_spec("loss", direction = "minimize"))
  expect_warning(
    z <- smf_tune_objective(sp, smf_tuning_spec("grid", budget = 4, objectives = obj, seed = 7),
                            function(cfg) c(loss = (cfg$a - 3)^2 + (cfg$b - 30)^2 / 100)),
    "smaller than the grid")
  expect_equal(nrow(z@archive), 4L)
  # Truncation in grid order would only ever evaluate b = 10.
  expect_true(any(z@archive$b == 30))
  expect_true(any(vapply(z@warnings, function(w) w@code, character(1)) ==
                    "GRID_BUDGET_BELOW_GRID"))
  # Random search over a discrete space smaller than the budget warns too.
  expect_warning(
    z2 <- smf_tune_objective(smf_search_space(x = smf_param_int(values = 1:2)),
                             smf_tuning_spec("random", budget = 20, objectives = obj, seed = 7),
                             function(cfg) c(loss = cfg$x)),
    "unique configuration")
  expect_equal(nrow(z2@archive), 2L)
  expect_true(any(vapply(z2@warnings, function(w) w@code, character(1)) ==
                    "RANDOM_SEARCH_UNIQUE_BELOW_BUDGET"))
})
