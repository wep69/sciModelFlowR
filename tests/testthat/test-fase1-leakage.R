# Fase 1 regression tests: B1-B4 (leakage affine/recoded, managed-entry
# audit for resample/tune/benchmark, supplied split/resamples vs declared
# design, external-validation overlap). Each block maps to the audit probe
# that originally ran with near-zero error / silent design violation.

.fase1_spec <- function(predictors, design = smf_design_spec(id_column = "id"),
                        resampling = smf_resampling_spec("holdout", seed = 1L),
                        target = "y", task = "regression",
                        model = "linear_regression",
                        metrics = list(smf_metric_spec("rmse")),
                        id_column = "id") {
  smf_experiment_spec(
    task = smf_task_spec(task, target,
                         positive_label = if (task == "binary") "yes" else NULL),
    data = smf_data_spec(target, predictors, id_column = id_column),
    design = design,
    preprocessing = smf_preprocess_spec(),
    resampling = resampling,
    model = smf_model_spec(model, "stats"),
    metrics = metrics)
}

.fase1_codes <- function(records) vapply(records, function(w) w@code, character(1))

.fase1_regression <- function(n = 200L, seed = 1L) {
  set.seed(seed)
  x <- rnorm(n); y <- 1 + 2 * x + rnorm(n, 0, 0.5)
  data.frame(id = sprintf("obs%03d", seq_len(n)), x = x, y = y,
             affine = 2 * y + 1, near = y + rnorm(n, 0, 0.001), copy = y)
}

.fase1_grouped <- function(seed = 2L) {
  set.seed(seed)
  grp <- rep(1:20, each = 5)
  d <- data.frame(id = sprintf("obs%03d", 1:100), grp = grp, x = rnorm(100))
  d$y <- d$grp * 0.1 + d$x + rnorm(100, 0, 0.5)
  d
}

.fase1_grouped_spec <- function() {
  .fase1_spec("x",
              design = smf_design_spec(id_column = "id", group_columns = "grp"),
              resampling = smf_resampling_spec("group", n_splits = 5,
                                               parameters = list(groups = "grp")))
}

# --- B1: affine / near-exact / recoded leakage is blocking -------------------

test_that("B1: affine and near-exact target copies are blocking findings", {
  d <- .fase1_regression()
  findings <- smf_detect_leakage(d, smf_data_spec("y", c("x", "affine", "near", "copy"),
                                                  id_column = "id"))
  expect_setequal(.fase1_codes(findings),
                  c("LEAKAGE_AFFINE_TARGET_COPY", "LEAKAGE_NEAR_EXACT_NUMERIC",
                    "LEAKAGE_EXACT_TARGET_COPY"))
  expect_true(all(vapply(findings, function(w) w@severity, character(1)) == "blocking"))
  expect_true(all(!vapply(findings, function(w) w@override_allowed, logical(1))))
})

test_that("B1: monotone and rounded target copies are blocking", {
  d <- .fase1_regression()
  d$rank_copy <- rank(d$y)
  d$rounded <- round(d$y, 2)
  codes <- .fase1_codes(smf_detect_leakage(
    d, smf_data_spec("y", c("rank_copy", "rounded"), id_column = "id")))
  expect_true("LEAKAGE_MONOTONE_TARGET_COPY" %in% codes)
  expect_true("LEAKAGE_NEAR_EXACT_NUMERIC" %in% codes)
})

test_that("B1: recoded binary target copies are blocking in every encoding", {
  set.seed(3)
  n <- 200
  d <- data.frame(id = seq_len(n), x = rnorm(n))
  d$y <- factor(ifelse(d$x + rnorm(n) > 0, "yes", "no"), levels = c("no", "yes"))
  d$copy01 <- as.integer(d$y == "yes")          # 0/1 for no/yes (audit probe)
  d$copy12 <- ifelse(d$y == "yes", 2L, 1L)      # shifted codes
  d$synonym <- ifelse(d$y == "yes", "pos", "neg")
  d$swapped <- factor(ifelse(d$y == "yes", "no", "yes"), levels = c("no", "yes"))
  findings <- smf_detect_leakage(
    d, smf_data_spec("y", c("x", "copy01", "copy12", "synonym", "swapped"),
                     id_column = "id"))
  expect_setequal(vapply(findings, function(w) w@evidence$feature, character(1)),
                  c("copy01", "copy12", "synonym", "swapped"))
  expect_true(all(.fase1_codes(findings) == "LEAKAGE_RECODED_TARGET_COPY"))
})

test_that("B1: a strong but non-deterministic predictor is not leakage", {
  set.seed(4)
  n <- 300; x <- rnorm(n)
  d <- data.frame(id = seq_len(n), x = x, y = x + rnorm(n, 0, 0.2)) # |r| ~ 0.98
  expect_length(smf_detect_leakage(d, smf_data_spec("y", "x", id_column = "id")), 0L)
  fit <- smf_fit_experiment(.fase1_spec("x"), d)
  expect_true(all(is.finite(fit@metrics$value)))
})

test_that("B1: affine leakage aborts a managed experiment", {
  d <- .fase1_regression()
  expect_error(smf_fit_experiment(.fase1_spec(c("x", "affine")), d),
               class = "smf_leakage_error")
  expect_error(smf_fit_experiment(.fase1_spec(c("x", "near")), d),
               class = "smf_leakage_error")
})

test_that("B1: recoded binary leakage aborts a managed classification", {
  set.seed(3)
  n <- 200
  d <- data.frame(id = seq_len(n), x = rnorm(n))
  d$y <- factor(ifelse(d$x + rnorm(n) > 0, "yes", "no"), levels = c("no", "yes"))
  d$copy01 <- as.integer(d$y == "yes")
  spec <- .fase1_spec(c("x", "copy01"), task = "binary",
                      model = "logistic_regression",
                      metrics = list(smf_metric_spec("log_loss")))
  expect_error(smf_fit_experiment(spec, d), class = "smf_leakage_error")
})

test_that("B1: duplicate declared IDs are a blocking audit finding", {
  d <- .fase1_regression(50L)
  d$id[2] <- d$id[1]
  audit <- smf_audit_data(d, smf_data_spec("y", "x", id_column = "id"))
  dup <- audit@quality_flags[.fase1_codes(audit@quality_flags) == "DUPLICATE_IDS"]
  expect_length(dup, 1L)
  expect_identical(dup[[1]]@severity, "blocking")
  expect_error(smf_fit_experiment(.fase1_spec("x"), d), class = "smf_leakage_error")
})

# --- B2: resample / tune / benchmark entries audit leakage -------------------

test_that("B2: resample experiment audits leakage before fitting folds", {
  d <- .fase1_regression()
  spec <- .fase1_spec(c("x", "copy"),
                      resampling = smf_resampling_spec("kfold", n_splits = 5))
  expect_error(smf_resample_experiment(spec, d), class = "smf_leakage_error")
})

test_that("B2: tuning audits leakage before evaluating configurations", {
  d <- .fase1_regression()
  spec <- .fase1_spec(c("x", "affine"),
                      resampling = smf_resampling_spec("kfold", n_splits = 2))
  space <- smf_search_space(dummy = smf_param_dbl(values = c(0, 1)))
  expect_error(
    smf_tune(spec, d, space,
             smf_tuning_spec("grid", budget = 2,
                             objectives = list(smf_metric_spec("rmse", "minimize")))),
    class = "smf_leakage_error")
})

test_that("B2: benchmark audits leakage before fitting candidates", {
  d <- .fase1_regression()
  bench <- smf_benchmark_spec(
    candidates = list(a = smf_model_spec("linear_regression", "stats"),
                      b = smf_model_spec("linear_regression", "stats")),
    metrics = list(smf_metric_spec("rmse", "minimize")),
    resampling = smf_resampling_spec("kfold", n_splits = 2))
  expect_error(smf_benchmark(.fase1_spec(c("x", "affine")), d, bench),
               class = "smf_leakage_error")
})

# --- B3: supplied split/resamples must respect the declared design -----------

test_that("B3: supplied row-wise k-fold cannot bypass a grouped design", {
  d <- .fase1_grouped(); spec <- .fase1_grouped_spec()
  kfold <- smf_vfold_cv(d, 5, id_column = "id", seed = 3L)
  expect_error(smf_resample_experiment(spec, d, resamples = kfold),
               class = "smf_design_mismatch_error")

  space <- smf_search_space(dummy = smf_param_dbl(values = c(0, 1)))
  expect_error(
    smf_tune(spec, d, space,
             smf_tuning_spec("grid", budget = 2,
                             objectives = list(smf_metric_spec("rmse", "minimize"))),
             resamples = kfold),
    class = "smf_design_mismatch_error")

  bench <- smf_benchmark_spec(
    candidates = list(a = smf_model_spec("linear_regression", "stats"),
                      b = smf_model_spec("linear_regression", "stats")),
    metrics = list(smf_metric_spec("rmse", "minimize")))
  expect_error(smf_benchmark(spec, d, bench, resamples = kfold),
               class = "smf_design_mismatch_error")
})

test_that("B3: supplied group folds fit, and an explicit override is recorded", {
  d <- .fase1_grouped(); spec <- .fase1_grouped_spec()
  group_folds <- smf_group_vfold_cv(d, "grp", v = 5, id_column = "id", seed = 3L)
  ok <- smf_resample_experiment(spec, d, resamples = group_folds)
  expect_equal(nrow(ok@aggregate), 1L)
  expect_length(ok@warnings, 0L)

  kfold <- smf_vfold_cv(d, 5, id_column = "id", seed = 3L)
  overridden <- smf_resample_experiment(spec, d, resamples = kfold, override = TRUE)
  expect_true("SPLIT_GROUP_OVERLAP" %in% .fase1_codes(overridden@warnings))
  expect_true(all(vapply(overridden@warnings, function(w) w@severity, character(1)) == "high"))

  space <- smf_search_space(dummy = smf_param_dbl(values = c(0, 1)))
  tuned <- smf_tune(spec, d, space,
                    smf_tuning_spec("grid", budget = 2,
                                    objectives = list(smf_metric_spec("rmse", "minimize"))),
                    resamples = kfold, override = TRUE)
  expect_true(nrow(tuned@archive) >= 1L)
})

test_that("B3: supplied holdout geometry is judged against the design", {
  d <- .fase1_grouped(); spec <- .fase1_grouped_spec()
  row_wise <- smf_holdout_split(d, 0.8, id_column = "id", seed = 3L)
  expect_error(smf_fit_experiment(spec, d, split = row_wise),
               class = "smf_design_mismatch_error")

  group_folds <- smf_group_vfold_cv(d, "grp", v = 5, id_column = "id", seed = 3L)
  fit <- smf_fit_experiment(spec, d, split = group_folds@splits[[1]])
  expect_true(all(is.finite(fit@metrics$value)))
  # The same grouped split is also valid under a holdout method declaration:
  # geometry, not the declared method, decides for supplied splits.
  holdout_spec <- .fase1_spec(
    "x", design = smf_design_spec(id_column = "id", group_columns = "grp"))
  fit2 <- smf_fit_experiment(holdout_spec, d, split = group_folds@splits[[1]])
  expect_true(all(is.finite(fit2@metrics$value)))
})

test_that("B3: supplied splits cannot train on the future under a time design", {
  set.seed(5)
  d <- data.frame(id = 1:100, time = 1:100, x = rnorm(100))
  d$y <- 0.05 * d$time + d$x + rnorm(100, 0, 0.5)
  spec <- .fase1_spec(
    "x", design = smf_design_spec(id_column = "id", time_column = "time"),
    resampling = smf_resampling_spec("time_series",
                                     parameters = list(time = "time", initial = 60,
                                                       assess = 10)))
  random_folds <- smf_vfold_cv(d, 5, id_column = "id", seed = 3L)
  expect_error(smf_resample_experiment(spec, d, resamples = random_folds),
               class = "smf_design_mismatch_error")
  time_folds <- smf_time_cv(d, "time", initial = 60, assess = 10, id_column = "id")
  ok <- smf_resample_experiment(spec, d, resamples = time_folds)
  expect_equal(nrow(ok@aggregate), 1L)
})

test_that("B3: supplied row-wise folds cannot bypass a spatial design", {
  set.seed(6)
  grid <- expand.grid(lon = 1:10, lat = 1:10)
  d <- data.frame(id = 1:100, lon = grid$lon, lat = grid$lat, x = rnorm(100))
  d$y <- d$lon * 0.1 + d$x + rnorm(100, 0, 0.5)
  spec <- .fase1_spec(
    "x", design = smf_design_spec(id_column = "id",
                                  coordinate_columns = c("lon", "lat")),
    resampling = smf_resampling_spec("spatial", n_splits = 4,
                                     parameters = list(coords = c("lon", "lat"),
                                                       scheme = "block",
                                                       n_x = 2, n_y = 2)))
  kfold <- smf_vfold_cv(d, 5, id_column = "id", seed = 3L)
  expect_error(smf_resample_experiment(spec, d, resamples = kfold),
               class = "smf_design_mismatch_error")
  spatial_folds <- smf_spatial_cv(d, c("lon", "lat"), v = 4, scheme = "block",
                                  id_column = "id", n_x = 2, n_y = 2)
  ok <- smf_resample_experiment(spec, d, resamples = spatial_folds)
  expect_equal(nrow(ok@aggregate), 1L)
})

test_that("B3: a split built for reordered data is rejected by ID identity", {
  d <- .fase1_regression(100L)
  split <- smf_holdout_split(d, 0.8, id_column = "id", seed = 3L)
  shuffled <- d[rev(seq_len(nrow(d))), ]
  expect_error(smf_fit_experiment(.fase1_spec("x"), shuffled, split = split),
               class = "smf_leakage_error")
})

test_that("B3: a split without stored IDs fits with an unverified-ID warning", {
  d <- .fase1_grouped(); spec <- .fase1_grouped_spec()
  group_folds <- smf_group_vfold_cv(d, "grp", v = 5, seed = 3L) # no id_column
  fit <- smf_fit_experiment(spec, d, split = group_folds@splits[[1]])
  expect_true("SPLIT_ID_UNVERIFIED" %in%
                .fase1_codes(fit@manifest@warnings))
  # Membership is normalized against the declared ID column for later checks.
  expect_identical(fit@split@test_ids, d$id[fit@split@test_index])
})

# --- B4: external validation must be disjoint from development ---------------

test_that("B4: external rows overlapping development are rejected", {
  d <- .fase1_regression()
  fit <- smf_fit_experiment(.fase1_spec("x"), d)
  expect_error(smf_external_validate(fit, d[fit@split@test_index, ], id_column = "id"),
               class = "smf_leakage_error")
  expect_error(smf_external_validate(fit, d[fit@split@train_index[1:5], ], id_column = "id"),
               class = "smf_leakage_error")
  expect_error(smf_external_validate(fit, d, id_column = "id"),
               class = "smf_leakage_error")
  # The declared ID column is used even when id_column is not repeated.
  expect_error(smf_external_validate(fit, d[fit@split@test_index, ]),
               class = "smf_leakage_error")
})

test_that("B4: genuinely external rows validate with a disjointness proof", {
  d <- .fase1_regression()
  fit <- smf_fit_experiment(.fase1_spec("x"), d)
  set.seed(9)
  external <- data.frame(id = 1001:1020, x = rnorm(20))
  external$y <- 1 + 2 * external$x + rnorm(20, 0, 0.5)
  out <- smf_external_validate(fit, external, id_column = "id")
  expect_true(all(is.finite(out@metrics$value)))
  expect_identical(out@provenance$overlap_check, "id_disjoint")
  expect_length(out@warnings, 0L)
})

test_that("B4: unverifiable external identity is explicit, never silent", {
  d <- .fase1_regression()
  fit <- smf_fit_experiment(.fase1_spec("x"), d)
  set.seed(9)
  external <- data.frame(x = rnorm(20))
  external$y <- 1 + 2 * external$x + rnorm(20, 0, 0.5)
  # Declared ID column absent from external data: cannot prove disjointness.
  expect_error(smf_external_validate(fit, external), class = "smf_leakage_error")
  # Conflicting ID column cannot be compared with development IDs.
  external$other_id <- 1001:1020
  expect_error(smf_external_validate(fit, external, id_column = "other_id"),
               class = "smf_leakage_error")
  # Duplicate external IDs are rejected.
  external$id <- c(1001:1019, 1001L)
  expect_error(smf_external_validate(fit, external, id_column = "id"),
               class = "smf_leakage_error")
})

test_that("B4: without any declared ID, external overlap is flagged unverifiable", {
  set.seed(10)
  n <- 100; x <- rnorm(n)
  d <- data.frame(x = x, y = 1 + 2 * x + rnorm(n, 0, 0.5))
  spec <- .fase1_spec("x", design = smf_design_spec(), id_column = character())
  fit <- smf_fit_experiment(spec, d)
  external <- data.frame(x = rnorm(20))
  external$y <- 1 + 2 * external$x + rnorm(20, 0, 0.5)
  out <- smf_external_validate(fit, external)
  expect_true("EXTERNAL_OVERLAP_UNVERIFIABLE" %in% .fase1_codes(out@warnings))
  expect_identical(out@provenance$overlap_check, "unverifiable_no_id")
})
