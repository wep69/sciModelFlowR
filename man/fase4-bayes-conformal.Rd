\name{fase4-bayes-conformal}
\alias{fase4-bayes-conformal}
\alias{smf_bayes_effects}
\alias{smf_bayes_r2}
\alias{smf_bayes_prior_sensitivity}
\alias{smf_bayes_sbc}
\alias{smf_bayes_loo_diagnose}
\alias{smf_calibration_corp}
\alias{smf_conformal_jackknife_plus}
\alias{smf_conformal_coverage_simulation}
\alias{smf_applicability_domain}
\title{Bayesian effects, calibration decomposition and conformal diagnostics}
\usage{
smf_bayes_effects(fit, variables = NULL, rope = NULL, threshold = 0, probs = c(0.89,
  0.95))
smf_bayes_r2(fit, probs = c(0.89, 0.95))
smf_bayes_prior_sensitivity(fit, scale_factors = c(0.5, 2),
  sensitivity_threshold = 0.1, ndraws = 4000L, seed = 260917L)
smf_bayes_sbc(n_sim = 200L, n = 40L, priors = list(), ndraws = 199L, seed = 260917L)
smf_bayes_loo_diagnose(x)
smf_calibration_corp(truth, probabilities, positive_label = NULL)
smf_conformal_jackknife_plus(truth, loo_prediction, loo_new_prediction, level = 0.95)
smf_conformal_coverage_simulation(reps = 200L, n_train = 100L, n_cal = 100L,
  n_test = 200L, level = 0.95, seed = 260917L)
smf_applicability_domain(train, new_data, threshold_quantile = 0.95)
}
\arguments{
\item{fit}{Fitted model/result object returned by the corresponding fitting function.}
\item{variables}{Variable names to extract/summarize; NULL means all variables.}
\item{rope}{Region of practical equivalence bounds, declared explicitly; NULL reports no ROPE summary.}
\item{threshold}{Threshold value whose meaning depends on the function (decision, correlation, or effect threshold).}
\item{probs}{Probability levels for quantiles or interval summaries.}
\item{scale_factors}{Prior scale multipliers used in the sensitivity analysis.}
\item{sensitivity_threshold}{Threshold flagging prior sensitivity in the summary.}
\item{ndraws}{Number of draws; NULL uses the number stored in the fit where applicable.}
\item{seed}{Random seed for reproducibility.}
\item{n_sim}{Number of simulations attempted.}
\item{n}{Count whose meaning depends on the function (palette size, rows, configurations, or draws); see Usage defaults.}
\item{priors}{Named list of prior settings; semantics depend on the backend (see smf_bayes_prior()).}
\item{x}{Input object, predictor matrix/data frame, or result object, depending on the function; see the function list.}
\item{truth}{Observed outcome values aligned with predictions/probabilities.}
\item{probabilities}{Class-probability matrix aligned with truth; columns are class labels.}
\item{positive_label}{Label treated as the positive class; NULL uses the default label handling.}
\item{loo_prediction}{Leave-one-out predictions for the training observations.}
\item{loo_new_prediction}{Leave-one-out predictions for new points, aligned with truth as required by jackknife+.}
\item{level}{Nominal interval/coverage level, between 0 and 1.}
\item{reps}{Number of simulation repetitions.}
\item{n_train}{Training-set size in the coverage simulation.}
\item{n_cal}{Calibration-set size in the coverage simulation.}
\item{n_test}{Test-set size in the coverage simulation.}
\item{train}{Training data frame defining the applicability domain.}
\item{new_data}{New data frame to predict, explain, or diagnose.}
\item{threshold_quantile}{Quantile of training distances used as the applicability-domain threshold.}
}
\description{
Phase 4 additions: posterior effect summaries with declared ROPE (never automatic), Bayesian R2 distribution, native prior-scale sensitivity (not priorsense power-scaling), simulation-based calibration for the exact conjugate backend, PSIS-LOO Pareto-k diagnosis without automatic method switching, CORP isotonic reliability decomposition of the Brier score (Brier = MCB - DSC + UNC), jackknife+ conformal intervals, split-conformal coverage simulation under a declared DGP, and a native applicability-domain distance diagnostic (not CAST AOA/DI). Optional backends remain in Suggests and are never silently substituted.

Functions on this page:
\describe{
\item{\code{smf_bayes_effects()}}{Posterior effect summaries with declared ROPE.}
\item{\code{smf_bayes_r2()}}{Bayesian R-squared distribution (conjugate backend).}
\item{\code{smf_bayes_prior_sensitivity()}}{Prior-scale sensitivity for the conjugate backend.}
\item{\code{smf_bayes_sbc()}}{Simulation-based calibration for the conjugate backend.}
\item{\code{smf_bayes_loo_diagnose()}}{Diagnose PSIS-LOO Pareto-k values.}
\item{\code{smf_calibration_corp()}}{CORP reliability decomposition of the Brier score.}
\item{\code{smf_conformal_jackknife_plus()}}{Jackknife+ conformal intervals from leave-one-out predictions.}
\item{\code{smf_conformal_coverage_simulation()}}{Simulate split-conformal coverage under a declared DGP.}
\item{\code{smf_applicability_domain()}}{Applicability-domain diagnostic for new points.}
}
}
\details{
ROPE bounds, prior scale factors, and the coverage-simulation data-generating process are declared by the user; nothing is chosen automatically. Simulation-based calibration applies to the exact conjugate backend. Coverage simulation results describe the declared DGP only and do not certify coverage on other data.

This is a grouped reference page: Usage shows the exact signature of every function listed, and Arguments is the union of their parameters. Where a parameter name is reused, its description covers the common meaning and the function title above states its role in that function. Defaults are shown in Usage; choices shown as c(...) are matched against the first choice unless the function documents otherwise.
}
\value{Data frames or lists with declared uncertainty, guarantees and warnings, as documented in each function title below.}
\seealso{\link{bayesian-conformal-070}, \link{additional-api-070}}
\examples{
set.seed(1)
dat <- data.frame(x = rnorm(60))
dat$y <- 1 + 2 * dat$x + rnorm(60)
fit <- smf_bayes_fit(y ~ x, dat,
  bayesian = smf_bayesian_spec(draws = 2000L, seed = 42L))
smf_bayes_effects(fit, rope = c(-0.1, 0.1))
smf_bayes_r2(fit)
smf_calibration_corp(c("a", "b", "b", "a"),
  matrix(c(0.8, 0.2, 0.3, 0.7, 0.4, 0.6, 0.9, 0.1), ncol = 2,
         byrow = TRUE, dimnames = list(NULL, c("a", "b"))))
smf_applicability_domain(dat[, "x", drop = FALSE],
                         data.frame(x = c(0, 3)))
smf_conformal_coverage_simulation(reps = 20L, n_train = 40L,
                                  n_cal = 40L, n_test = 50L)
}
\keyword{models}
