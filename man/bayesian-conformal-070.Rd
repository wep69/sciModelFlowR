\name{bayesian-conformal-070}
\alias{bayesian-conformal-070}
\alias{smf_bayes_prior}
\alias{smf_bayes_fit}
\alias{smf_bayes_prior_predictive}
\alias{smf_bayes_draws}
\alias{smf_bayes_summary}
\alias{smf_bayes_epred}
\alias{smf_bayes_predict}
\alias{smf_bayes_diagnostic_flags}
\alias{smf_bayes_diagnose}
\alias{smf_bayes_pp_check}
\alias{smf_bayes_loo}
\alias{smf_bayes_compare}
\alias{smf_bayes_stacking}
\alias{smf_bart_fit}
\alias{smf_bart_predict}
\alias{smf_gp_fit}
\alias{smf_gp_predict}
\alias{smf_conformal_spec}
\alias{smf_conformal_fit}
\alias{smf_conformal_predict}
\alias{smf_conformal_coverage}
\alias{smf_conformal_diagnose}
\alias{smf_conformal_probably}
\alias{smf_conformal_predict_probably}
\alias{smf_uncertainty_descriptor}
\alias{smf_uncertainty_semantics}
\alias{smf_uncertainty_label}
\alias{smf_uncertainty_compare}
\alias{smf_uncertainty_validate}
\alias{smf_uncertainty_decompose}
\alias{smf_uncertainty_from_distribution}
\alias{smf_uncertainty_report}
\title{Bayesian modeling, conformal prediction, and typed uncertainty}
\usage{
smf_bayes_prior(spec = smf_bayesian_spec())
smf_bayes_fit(formula, data, bayesian = smf_bayesian_spec(), family = "gaussian",
  backend = c("conjugate_gaussian", "brms"), ...)
smf_bayes_prior_predictive(formula, data, bayesian = smf_bayesian_spec(),
  family = "gaussian", backend = c("conjugate_gaussian", "brms"), ndraws = 500L, ...)
smf_bayes_draws(fit, variables = NULL, format = c("matrix", "posterior"))
smf_bayes_summary(fit, probs = c(0.025, 0.5, 0.975))
smf_bayes_epred(fit, new_data, ndraws = NULL, seed = NULL)
smf_bayes_predict(fit, new_data, ndraws = NULL, seed = NULL)
smf_bayes_diagnostic_flags(summary, divergences = 0L, rhat_max = 1.01, min_ess = 400L,
  treedepth_saturated = NA_integer_, ebfmi = NA_real_, pareto_k = NULL,
  n_chains = NA_integer_)
smf_bayes_diagnose(fit, rhat_max = 1.01, min_ess = 400L)
smf_bayes_pp_check(fit, new_data, truth, ndraws = 500L, seed = 260917L,
  statistics = c("mean", "sd"))
smf_bayes_loo(fit)
smf_bayes_compare(...)
smf_bayes_stacking(..., method = "stacking")
smf_bart_fit(x, y, task = c("regression", "binary"), ndpost = 1000L, nskip = 500L,
  ntree = 200L, seed = 260917L, ...)
smf_bart_predict(fit, new_data)
smf_gp_fit(x, y, backend = c("native", "DiceKriging"), length_scale = 1,
  signal_variance = NULL, noise_variance = 0.1, optimize = FALSE, standardize = TRUE,
  jitter = 1e-08, ...)
smf_gp_predict(fit, new_data, include_noise = TRUE, level = 0.95)
smf_conformal_spec(method = c("split", "cv_plus", "full", "quantile", "aps"),
  level = 0.95, score = "auto", calibration_role = c("calibration", "out_of_fold"),
  exchangeability = c("iid", "group", "time", "spatial", "custom"), randomized = FALSE,
  parameters = list())
smf_conformal_fit(truth, prediction = NULL, spec = smf_conformal_spec(), design = NULL,
  fold_id = NULL, lower = NULL, upper = NULL, probabilities = NULL,
  calibration_ids = NULL, final_test_ids = NULL)
smf_conformal_predict(object, prediction = NULL, fold_predictions = NULL, lower = NULL,
  upper = NULL, probabilities = NULL)
smf_conformal_coverage(truth, prediction)
smf_conformal_diagnose(object, truth, prediction, tolerance = NULL, group = NULL)
smf_conformal_probably(object, method = c("split", "cv_plus", "full", "quantile"),
  cal_data = NULL, train_data = NULL, level = 0.95, ...)
smf_conformal_predict_probably(object, new_data, level = NULL, ...)
smf_uncertainty_descriptor(source, target, interval_type, level = 0.95,
  conditional_on = character())
smf_uncertainty_semantics()
smf_uncertainty_label(descriptor)
smf_uncertainty_compare(...)
smf_uncertainty_validate(descriptor)
smf_uncertainty_decompose(aleatoric, epistemic, total = NULL, method,
  identified = FALSE, provenance = list(), tolerance = 1e-08)
smf_uncertainty_from_distribution(distribution)
smf_uncertainty_report(...)
}
\arguments{
\item{spec}{Specification object created by the corresponding smf_*_spec() constructor; see the function list.}
\item{formula}{Model formula.}
\item{data}{Data frame (or data specification component) the function operates on; see the function list for its role in each function.}
\item{bayesian}{Bayesian specification created by smf_bayesian_spec(), or NULL when the component is absent.}
\item{family}{Model family name (for example a supervised family or a Bayesian likelihood family).}
\item{backend}{Backend name; one of the choices shown in Usage. Optional backends require their package to be installed.}
\item{...}{Additional arguments passed to methods or to the underlying backend/adapter, as applicable to the function.}
\item{ndraws}{Number of draws; NULL uses the number stored in the fit where applicable.}
\item{fit}{Fitted model/result object returned by the corresponding fitting function.}
\item{variables}{Variable names to extract/summarize; NULL means all variables.}
\item{format}{Output format; one of the choices shown in Usage.}
\item{probs}{Probability levels for quantiles or interval summaries.}
\item{new_data}{New data frame to predict, explain, or diagnose.}
\item{seed}{Random seed for reproducibility.}
\item{summary}{Posterior diagnostic summary table.}
\item{divergences}{Number of divergent transitions reported by the sampler.}
\item{rhat_max}{Maximum acceptable R-hat for Bayesian diagnostics.}
\item{min_ess}{Minimum effective sample size threshold for Bayesian diagnostics.}
\item{treedepth_saturated}{Number of transitions saturating maximum treedepth, or NA if unavailable.}
\item{ebfmi}{Energy Bayesian fraction of missing information, or NA if unavailable.}
\item{pareto_k}{Pareto-k values from PSIS-LOO, or NULL if unavailable.}
\item{n_chains}{Number of chains, or NA if unavailable.}
\item{truth}{Observed outcome values aligned with predictions/probabilities.}
\item{statistics}{Summary statistics compared in posterior predictive checks.}
\item{method}{Method name; one of the choices shown in Usage where choices are shown.}
\item{x}{Input object, predictor matrix/data frame, or result object, depending on the function; see the function list.}
\item{y}{Outcome vector aligned with x.}
\item{task}{Task specification created by smf_task_spec(), or task name declared in an architecture/adapter.}
\item{ndpost}{Number of posterior draws kept by the BART adapter.}
\item{nskip}{Number of burn-in draws discarded by the BART adapter.}
\item{ntree}{Number of trees in the BART adapter.}
\item{length_scale}{Gaussian-process kernel length scale.}
\item{signal_variance}{Gaussian-process signal variance; NULL uses the default estimate.}
\item{noise_variance}{Gaussian-process observation-noise variance.}
\item{optimize}{Whether Gaussian-process hyperparameters are optimized.}
\item{standardize}{Whether inputs/outputs are standardized in the Gaussian-process fit.}
\item{jitter}{Numerical jitter added to the Gaussian-process covariance diagonal.}
\item{include_noise}{Whether predictive intervals include observation noise.}
\item{level}{Nominal interval/coverage level, between 0 and 1.}
\item{score}{Conformal nonconformity score name; "auto" selects by task.}
\item{calibration_role}{Declared role of the calibration data; one of the choices shown in Usage.}
\item{exchangeability}{Declared exchangeability assumption for conformal inference; one of the choices shown in Usage.}
\item{randomized}{Whether randomized conformal p-values/intervals are declared.}
\item{parameters}{Named list of additional method/backend parameters.}
\item{prediction}{Prediction vector or prediction object aligned with truth.}
\item{design}{Scientific design specification created by smf_design_spec(); NULL uses defaults or no declared design, depending on the function.}
\item{fold_id}{Fold identifier for each calibration observation.}
\item{lower}{Lower bound of a tuning parameter, or lower interval bound vector, depending on the function.}
\item{upper}{Upper bound of a tuning parameter, or upper interval bound vector, depending on the function.}
\item{probabilities}{Class-probability matrix aligned with truth; columns are class labels.}
\item{calibration_ids}{Row identifiers of calibration observations, used to check separation from final test rows.}
\item{final_test_ids}{Row identifiers of final test observations, used to check separation from calibration rows.}
\item{object}{Result, fit, or adapter object the function operates on.}
\item{fold_predictions}{Out-of-fold predictions used by fold-based conformal methods.}
\item{tolerance}{Numeric tolerance, or named list of tolerances, for validation/diagnostic comparisons.}
\item{group}{Optional grouping vector for coverage diagnostics.}
\item{cal_data}{Calibration data for the optional probably conformal adapter.}
\item{train_data}{Training data for the optional probably conformal adapter.}
\item{source}{Declared source of calibration data or of an uncertainty statement.}
\item{target}{Target/outcome column name, or declared uncertainty target, depending on the function.}
\item{interval_type}{Declared interval semantics (for example percentile, conformal, credible).}
\item{conditional_on}{Names of quantities the uncertainty statement is conditional on.}
\item{descriptor}{Typed uncertainty descriptor created by smf_uncertainty_descriptor().}
\item{aleatoric}{Aleatoric (irreducible) uncertainty component, or NULL if not identified.}
\item{epistemic}{Epistemic (model) uncertainty component.}
\item{total}{Total uncertainty component, or NULL if not supplied.}
\item{identified}{Whether the uncertainty components are declared scientifically identifiable.}
\item{provenance}{Named list of provenance information attached to the decomposition.}
\item{distribution}{Distribution name, distribution specification component, or prediction distribution object, depending on the function.}
}
\description{
Version 0.7.0 interfaces for Bayesian reference and optional backend workflows, posterior diagnostics and predictive checks, BART and Gaussian-process adapters, conformal prediction, empirical coverage diagnostics, and typed uncertainty semantics.

Functions on this page:
\describe{
\item{\code{smf_bayes_prior()}}{Inspect the Bayesian prior contract.}
\item{\code{smf_bayes_fit()}}{Fit a Bayesian model through a package-native or optional backend.}
\item{\code{smf_bayes_prior_predictive()}}{Generate prior-predictive draws.}
\item{\code{smf_bayes_draws()}}{Extract posterior draws.}
\item{\code{smf_bayes_summary()}}{Summarize posterior draws.}
\item{\code{smf_bayes_epred()}}{Draw expected posterior predictions.}
\item{\code{smf_bayes_predict()}}{Draw from the posterior predictive distribution.}
\item{\code{smf_bayes_diagnostic_flags()}}{Convert posterior diagnostic summaries into structured warnings.}
\item{\code{smf_bayes_diagnose()}}{Diagnose Bayesian posterior computation.}
\item{\code{smf_bayes_pp_check()}}{Posterior predictive checks using numerical summaries.}
\item{\code{smf_bayes_loo()}}{Compute PSIS-LOO for a Bayesian fit.}
\item{\code{smf_bayes_compare()}}{Compare Bayesian models by PSIS-LOO.}
\item{\code{smf_bayes_stacking()}}{Compute Bayesian stacking weights.}
\item{\code{smf_bart_fit()}}{Fit a Bayesian additive regression tree adapter.}
\item{\code{smf_bart_predict()}}{Predict from a BART fit as a posterior-sample distribution.}
\item{\code{smf_gp_fit()}}{Fit Gaussian-process regression.}
\item{\code{smf_gp_predict()}}{Predict from Gaussian-process regression.}
\item{\code{smf_conformal_spec()}}{Create a conformal-prediction specification.}
\item{\code{smf_conformal_fit()}}{Fit a package-native conformal calibrator.}
\item{\code{smf_conformal_predict()}}{Predict conformal intervals or classification sets.}
\item{\code{smf_conformal_coverage()}}{Estimate empirical conformal coverage.}
\item{\code{smf_conformal_diagnose()}}{Diagnose observed conformal coverage.}
\item{\code{smf_conformal_probably()}}{Use tidymodels probably conformal adapters.}
\item{\code{smf_conformal_predict_probably()}}{Predict with a probably conformal adapter result.}
\item{\code{smf_uncertainty_descriptor()}}{Create a typed uncertainty descriptor.}
\item{\code{smf_uncertainty_semantics()}}{Return the package uncertainty-semantics registry.}
\item{\code{smf_uncertainty_label()}}{Label an uncertainty descriptor without erasing its semantics.}
\item{\code{smf_uncertainty_compare()}}{Compare typed uncertainty descriptors.}
\item{\code{smf_uncertainty_validate()}}{Validate uncertainty semantics.}
\item{\code{smf_uncertainty_decompose()}}{Decompose uncertainty only when components are scientifically identifiable.}
\item{\code{smf_uncertainty_from_distribution()}}{Extract a typed decomposition from compatible prediction distributions.}
\item{\code{smf_uncertainty_report()}}{Build a concise uncertainty report.}
}
}
\details{
Bayesian intervals, posterior predictive intervals, bootstrap intervals, confidence intervals, and conformal intervals are not treated as interchangeable. The package-native conformal engine keeps calibration data separate from final assessment data and records the exchangeability assumptions associated with marginal coverage statements. Aleatoric/epistemic decomposition is returned only when the implementation can identify the requested components. Optional backends (brms, dbarts for BART, loo for PSIS-LOO, probably for conformal adapters) require their package to be installed; the package-native conjugate Gaussian, Gaussian-process, and conformal paths used in the examples need no optional package. For the conjugate backend, priors$beta_sd is a conditional scale relative to sigma, not the marginal prior standard deviation of beta (see smf_bayes_prior()).

This is a grouped reference page: Usage shows the exact signature of every function listed, and Arguments is the union of their parameters. Where a parameter name is reused, its description covers the common meaning and the function title above states its role in that function. Defaults are shown in Usage; choices shown as c(...) are matched against the first choice unless the function documents otherwise.
}
\value{Depending on the function, an S7 Bayesian/conformal result object, a PredictionDistribution, an uncertainty descriptor/decomposition, or a portable diagnostic/summary object.}
\seealso{\link{fase4-bayes-conformal}, \link{smf_core_api}, \link{additional-api-070}}
\examples{
set.seed(1)
dat <- data.frame(x = rnorm(60)); dat$y <- 1 + 2 * dat$x + rnorm(60)
fit <- smf_bayes_fit(y ~ x, dat,
  bayesian = smf_bayesian_spec(draws = 500L, seed = 42L))
smf_bayes_summary(fit)
smf_bayes_diagnose(fit)
cf <- smf_conformal_fit(truth = dat$y[1:30], prediction = dat$y[1:30] + 0.1)
pred <- smf_conformal_predict(cf, prediction = dat$y[31:60])
smf_conformal_coverage(dat$y[31:60], pred)
ud <- smf_uncertainty_descriptor("conformal", "prediction", "conformal")
smf_uncertainty_label(ud)
gp <- smf_gp_fit(dat$x, dat$y)
smf_gp_predict(gp, data.frame(x = c(0, 1)))
}
\keyword{models}
