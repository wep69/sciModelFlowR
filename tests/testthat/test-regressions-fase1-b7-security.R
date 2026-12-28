# Fase 1 regression tests: B7 (conjugate prior vs prior-predictive semantics
# of beta_sd), bundle trusted/checksum bypass, and tracking path traversal.

test_that("B7: prior-predictive draws use the same NIG prior as the posterior", {
  # beta_sd = 1 with sigma2 concentrated near 100. Under the conjugate
  # (normal-inverse-gamma) prior beta | sigma2 ~ N(0, sigma2 * 1), so the
  # prior-predictive variance is Var(beta) + E[sigma2] ~= 100 + 100 = 200,
  # not 1 + 100 = 101 as an independent beta ~ N(0, 1) prior would give.
  sp <- smf_bayesian_spec(
    priors = list(beta_mean = 0, beta_sd = 1, sigma_shape = 10001, sigma_rate = 1000000),
    draws = 20000L, seed = 42L)
  pp <- smf_bayes_prior_predictive(y ~ 1, data.frame(y = 0), bayesian = sp, ndraws = 50000L)
  expect_lt(abs(mean(pp[1, ])), 0.5)
  expect_gt(var(pp[1, ]), 180)
  expect_lt(var(pp[1, ]), 220)

  # The posterior under that same prior: intercept-only, n = 10, mean(y) =
  # 12.11, analytic NIG posterior mean 121.1 / 11 = 11.01 (SD about 3).
  fit <- smf_bayes_fit(y ~ 1, data.frame(y = rep(12.11, 10)),
                       bayesian = sp, backend = "conjugate_gaussian")
  expect_lt(abs(mean(fit@draws[, "(Intercept)"]) - 121.1 / 11), 0.15)
  expect_lt(abs(sd(fit@draws[, "(Intercept)"]) - 3.04), 0.3)
})

test_that("B7: beta_sd is declared a conditional scale, not the marginal prior SD", {
  sp <- smf_bayesian_spec(
    priors = list(beta_mean = 0, beta_sd = 2, sigma_shape = 3, sigma_rate = 8),
    draws = 500L, seed = 1L)
  fit <- smf_bayes_fit(y ~ 1, data.frame(y = rnorm(20)), bayesian = sp,
                       backend = "conjugate_gaussian")
  # Marginal prior SD = beta_sd * sqrt(rate / (shape - 1)) = 2 * sqrt(8/2) = 4.
  expect_equal(fit@fit$prior$marginal_sd, 4)
  expect_equal(fit@fit$prior$beta_sd, 2)
  expect_match(smf_bayes_prior(sp)$beta_sd_semantics, "not the marginal prior SD",
               fixed = TRUE)
  expect_error(
    smf_bayes_prior_predictive(y ~ 1, data.frame(y = 0),
      bayesian = smf_bayesian_spec(priors = list(beta_sd = -1))),
    "positive finite")
  expect_error(
    smf_bayes_prior_predictive(y ~ x, data.frame(y = 0, x = 1),
      bayesian = smf_bayesian_spec(priors = list(beta_mean = c(0, 0, 0)))),
    "one finite value per")
})

.fase1_linear_result <- function() {
  d <- smf_load_dataset("gold_linear_regression")
  spec <- smf_experiment_spec(
    task = smf_task_spec("regression", "yield"),
    data = smf_data_spec("yield", c("nitrogen", "rainfall", "soil_n"), id_column = "obs_id"),
    design = smf_design_spec(id_column = "obs_id"),
    preprocessing = smf_preprocess_spec("median", center = TRUE, scale = TRUE),
    resampling = smf_resampling_spec("holdout", train_prop = .8, seed = 260915L),
    model = smf_model_spec("linear_regression", "stats"),
    metrics = list(smf_metric_spec("rmse")))
  smf_fit_experiment(spec, d)
}

.fase1_edit_manifest <- function(path, fn) {
  m <- jsonlite::fromJSON(file.path(path, "manifest.json"), simplifyVector = FALSE)
  writeLines(jsonlite::toJSON(fn(m), auto_unbox = TRUE, pretty = TRUE),
             file.path(path, "manifest.json"))
}
.fase1_rehash <- function(path) sciModelFlowR:::.smf_write_checksum_manifest(path)

test_that("trusted bypass: deleting checksum lines cannot hide opaque state", {
  res <- .fase1_linear_result()
  path <- tempfile("bundle-"); smf_save_bundle(res, path, mode = "opaque")
  .fase1_edit_manifest(path, function(m) { m$unsafe <- FALSE; m })
  cs <- readLines(file.path(path, "checksums.sha256"))
  keep <- !grepl("  (manifest\\.json|model/model\\.rds|features\\.rds)$", cs)
  writeLines(cs[keep], file.path(path, "checksums.sha256"))
  expect_error(smf_validate_bundle(path), class = "smf_persistence_error")
  expect_error(smf_load_bundle(path), class = "smf_persistence_error")
})

test_that("trusted bypass: rehashed unsafe=FALSE still requires trusted=TRUE", {
  res <- .fase1_linear_result()
  path <- tempfile("bundle-"); smf_save_bundle(res, path, mode = "opaque")
  .fase1_edit_manifest(path, function(m) { m$unsafe <- FALSE; m })
  .fase1_rehash(path)  # checksums are not a signature; attacker recomputes them
  val <- smf_validate_bundle(path)
  expect_true(val@valid)
  expect_true("model/model.rds" %in% val@unsafe_components)
  expect_gte(length(val@warnings), 1L)
  expect_error(smf_load_bundle(path), class = "smf_security_error")
  b <- smf_load_bundle(path, trusted = TRUE)
  expect_false(b@safe)
})

test_that("trusted bypass: planted .rds or unknown file in a portable bundle requires trust", {
  res <- .fase1_linear_result()
  path <- tempfile("bundle-"); smf_save_bundle(res, path, mode = "portable")
  saveRDS(list(payload = 1), file.path(path, "payload.rds")); .fase1_rehash(path)
  expect_true("payload.rds" %in% smf_validate_bundle(path)@unsafe_components)
  expect_error(smf_load_bundle(path), class = "smf_security_error")
  expect_false(smf_load_bundle(path, trusted = TRUE)@safe)

  path2 <- tempfile("bundle-"); smf_save_bundle(res, path2, mode = "portable")
  writeLines("extra", file.path(path2, "notes.txt")); .fase1_rehash(path2)
  expect_true("notes.txt" %in% smf_validate_bundle(path2)@unsafe_components)
  expect_error(smf_load_bundle(path2), class = "smf_security_error")

  clean <- tempfile("bundle-"); smf_save_bundle(res, clean, mode = "portable")
  expect_true(smf_load_bundle(clean)@safe)
})

test_that("bundle validation confines checksum paths and whitelists model_storage", {
  res <- .fase1_linear_result()
  path <- tempfile("bundle-"); smf_save_bundle(res, path, mode = "portable")
  cs <- readLines(file.path(path, "checksums.sha256"))
  writeLines(c(cs, paste0(strrep("a", 64), "  ../outside.txt")),
             file.path(path, "checksums.sha256"))
  expect_error(smf_validate_bundle(path), class = "smf_security_error")

  path2 <- tempfile("bundle-"); smf_save_bundle(res, path2, mode = "opaque")
  .fase1_edit_manifest(path2, function(m) {
    m$model_storage <- "whatever"; m$unsafe <- FALSE; m
  })
  .fase1_rehash(path2)
  expect_error(smf_load_bundle(path2), class = "smf_security_error")

  path3 <- tempfile("bundle-"); smf_save_bundle(res, path3, mode = "portable")
  unlink(file.path(path3, "model", "model_state.json")); .fase1_rehash(path3)
  expect_error(smf_validate_bundle(path3), class = "smf_persistence_error")
})

test_that("bundle validation refuses symlinked files", {
  skip_on_os("windows")
  res <- .fase1_linear_result()
  path <- tempfile("bundle-"); smf_save_bundle(res, path, mode = "portable")
  unlink(file.path(path, "schema.json"))
  skip_if_not(file.symlink("/etc/hostname", file.path(path, "schema.json")),
              "cannot create symlink")
  .fase1_rehash(path)
  expect_error(smf_validate_bundle(path), class = "smf_security_error")
})

test_that("tracking confines artifact names, experiment, and run ids", {
  root <- tempfile("tracker-"); tr <- smf_tracker_local(root, "demo")
  run <- smf_start_run(tr)
  src <- tempfile(fileext = ".txt"); writeLines("hi", src)

  expect_error(smf_log_artifact(run, src, name = "../../x.txt"),
               class = "smf_security_error")
  expect_error(smf_log_artifact(run, src, name = "..\\..\\x.txt"),
               class = "smf_security_error")
  expect_error(smf_log_artifact(run, src, name = "/tmp/x.txt"),
               class = "smf_security_error")
  expect_false(file.exists(file.path(dirname(root), "x.txt")))

  # Nested relative artifact names remain supported, inside artifacts/.
  dest <- smf_log_artifact(run, src, name = "figures/plot.txt")
  expect_true(file.exists(file.path(run@path, "artifacts", "figures", "plot.txt")))
  expect_equal(normalizePath(dest),
               normalizePath(file.path(run@path, "artifacts", "figures", "plot.txt")))

  expect_error(smf_tracker_local(tempfile("tracker-"), "../evil"),
               class = "smf_security_error")
  expect_error(smf_tracking_spec("local", tempfile("tracker-"), "a/b"),
               class = "smf_security_error")
  expect_error(smf_start_run(tr, resume_run_id = "../../etc"),
               class = "smf_security_error")
  expect_error(smf_get_run(tr, "../x"), class = "smf_security_error")
  expect_equal(smf_get_run(tr, run@run_id)@run_id, run@run_id)
  expect_equal(nrow(smf_list_runs(tr)), 1L)
  # MLflow experiment names keep provider semantics (not a local directory).
  expect_equal(smf_tracking_spec("mlflow", experiment = "team/exp")@experiment,
               "team/exp")
})

test_that("tracking refuses to copy an artifact through a planted symlink", {
  skip_on_os("windows")
  root <- tempfile("tracker-"); tr <- smf_tracker_local(root, "demo")
  run <- smf_start_run(tr)
  src <- tempfile(fileext = ".txt"); writeLines("new", src)
  outside <- tempfile(fileext = ".txt"); writeLines("orig", outside)
  skip_if_not(file.symlink(outside, file.path(run@path, "artifacts", "link.txt")),
              "cannot create symlink")
  expect_error(smf_log_artifact(run, src, name = "link.txt"),
               class = "smf_security_error")
  expect_equal(readLines(outside), "orig")
})
