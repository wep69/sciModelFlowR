\name{additional-api-070}
\alias{additional-api-070}
\alias{smf_ale}
\alias{smf_apply_calibration}
\alias{smf_apply_imbalance}
\alias{smf_apply_representation}
\alias{smf_available_model_adapters}
\alias{smf_blocked_cv}
\alias{smf_bootstrap}
\alias{smf_bootstrap_interval}
\alias{smf_bootstrap_stability}
\alias{smf_build_representation}
\alias{smf_calibrate}
\alias{smf_calibration_report}
\alias{smf_calibration_spec}
\alias{smf_check_pseudoreplication}
\alias{smf_counterfactual}
\alias{smf_dist_cdf}
\alias{smf_dist_interval}
\alias{smf_dist_log_prob}
\alias{smf_dist_mean}
\alias{smf_dist_median}
\alias{smf_dist_quantile}
\alias{smf_dist_sample}
\alias{smf_dist_sd}
\alias{smf_dist_variance}
\alias{smf_evaluate_probabilistic}
\alias{smf_explain}
\alias{smf_explain_spec}
\alias{smf_explanation_agreement}
\alias{smf_explanation_domain}
\alias{smf_explanation_stability}
\alias{smf_external_split}
\alias{smf_feature_select_resamples}
\alias{smf_feature_spec}
\alias{smf_feature_stability}
\alias{smf_fit_model}
\alias{smf_group_vfold_cv}
\alias{smf_ice}
\alias{smf_imbalance_spec}
\alias{smf_local_explain}
\alias{smf_make_resampler}
\alias{smf_monte_carlo_cv}
\alias{smf_nested_resampler}
\alias{smf_optimize_threshold}
\alias{smf_pdp}
\alias{smf_permutation_importance}
\alias{smf_predict_distribution}
\alias{smf_predict_model}
\alias{smf_prediction_distribution}
\alias{smf_reporting_spec}
\alias{smf_resample_experiment}
\alias{smf_resample_manifest}
\alias{smf_select_features}
\alias{smf_shap}
\alias{smf_spatial_cv}
\alias{smf_time_cv}
\alias{smf_trace_features}
\alias{smf_validate_bootstrap_design}
\alias{smf_validate_resampling_design}
\alias{smf_vfold_cv}
\title{Additional workflow, resampling, probabilistic, and explainability interfaces}
\usage{
smf_ale(result, data, features = character(), bins = 20L, class = NULL)
smf_apply_calibration(calibration, probabilities)
smf_apply_imbalance(data, outcome, spec = smf_imbalance_spec(), context = c("analysis",
  "training", "assessment", "test"), seed = 260915L)
smf_apply_representation(result, newdata)
smf_available_model_adapters()
smf_blocked_cv(data, blocks, v = NULL, id_column = character(), seed = 260915L,
  shuffle = FALSE)
smf_bootstrap(data, spec, statistic, design = smf_design_spec(), override = FALSE)
smf_bootstrap_interval(result)
smf_bootstrap_stability(result)
smf_build_representation(data, outcome = character(), spec = smf_feature_spec("pca"),
  id_column = character(), context = c("global", "training"))
smf_calibrate(truth, probabilities, spec = smf_calibration_spec("platt"),
  training_data = NULL)
smf_calibration_report(truth, probabilities, bins = 10L, positive_label = NULL)
smf_calibration_spec(method = c("none", "platt", "isotonic", "multinomial", "beta"),
  source = c("analysis_holdout", "external_predictions"), calibration_prop = 0.2,
  bins = 10L, parameters = list())
smf_check_pseudoreplication(data, design, treatment = character())
smf_counterfactual(result, new_data, reference, target_value = NULL,
  target_class = NULL, threshold = 0.5, max_candidates = 5L)
smf_dist_cdf(dist, value)
smf_dist_interval(dist, level = 0.95)
smf_dist_log_prob(dist, value)
smf_dist_mean(dist)
smf_dist_median(dist)
smf_dist_quantile(dist, probs)
smf_dist_sample(dist, n = 1L, seed = NULL)
smf_dist_sd(dist)
smf_dist_variance(dist)
smf_evaluate_probabilistic(truth, distribution, metrics = c("log_loss", "brier",
  "ece"), level = 0.95)
smf_explain(result, data, spec = smf_explain_spec(), truth = NULL, new_data = NULL)
smf_explain_spec(methods = c("permutation", "pdp", "ale"), scope = c("both", "global",
  "local"), features = character(), background = c("training", "assessment",
  "explicit"), n_repeats = 20L, grid_size = 20L, ice_n = 50L,
  stability_resampling = NULL, seed = 260915L, parameters = list())
smf_explanation_agreement(explanations, top_k = 5L)
smf_explanation_domain(reference, new_data, features = intersect(names(reference),
  names(new_data)))
smf_explanation_stability(spec, data, explain = smf_explain_spec("permutation"),
  resamples = NULL, top_k = 5L, override = FALSE)
smf_external_split(data, domain, assessment_values, id_column = character(),
  seed = 260915L)
smf_feature_select_resamples(data, outcome, feature_spec, resamples,
  id_column = character())
smf_feature_spec(method = c("none", "nzv", "correlation", "vif", "mutual_information",
  "rfe", "sequential", "regularized", "tree", "stability", "pca", "pls"),
  n_features = NULL, threshold = 0.95, supervised = NULL, representation = character(),
  parameters = list())
smf_feature_stability(result)
smf_fit_model(task, model, x, y, weights = NULL)
smf_group_vfold_cv(data, groups, v = 5L, id_column = character(), seed = 260915L,
  shuffle = TRUE)
smf_ice(result, data, features = character(), grid_size = 20L, n = 50L, class = NULL,
  seed = 260915L)
smf_imbalance_spec(method = c("none", "weights", "downsample", "upsample", "smote",
  "bsmote", "smotenc", "smoten"), ratio = 1, neighbors = 5L, threshold = 0.5,
  parameters = list())
smf_local_explain(result, new_data, background, features = character(), class = NULL)
smf_make_resampler(data, spec, design = smf_design_spec(), task = NULL,
  override = FALSE)
smf_monte_carlo_cv(data, times = 10L, train_prop = 0.8, strata = character(),
  id_column = character(), seed = 260915L)
smf_nested_resampler(data, outer, inner, design = smf_design_spec(), task = NULL,
  override = FALSE)
smf_optimize_threshold(truth, probability, metric = c("balanced_accuracy", "f1", "mcc",
  "sensitivity", "specificity", "accuracy"), grid = seq(0.05, 0.95, by = 0.01),
  positive_label = NULL)
smf_pdp(result, data, features = character(), grid_size = 20L, class = NULL)
smf_permutation_importance(result, data, truth = NULL, metric = NULL,
  features = character(), n_repeats = 20L, seed = 260915L)
smf_predict_distribution(result, new_data = NULL)
smf_predict_model(fit, task, new_data, type = c("auto", "response", "prob"))
smf_prediction_distribution(representation = c("point", "class_probabilities",
  "samples", "quantiles", "parametric", "interval"), payload, uncertainty = NULL,
  capabilities = list())
smf_reporting_spec(sections = c("design", "audit", "performance", "calibration",
  "reproducibility"), formats = "markdown", include_manifest = TRUE,
  include_warnings = TRUE)
smf_resample_experiment(spec, data, resamples = NULL, override = FALSE)
smf_resample_manifest(x)
smf_select_features(data, outcome = character(), spec = smf_feature_spec(),
  id_column = character(), context = c("global", "training"))
smf_shap(result, background, new_data = background, nsim = 100L, class = NULL,
  seed = 260915L)
smf_spatial_cv(data, coords, v = 5L, scheme = c("block", "cluster", "buffered",
  "leave_location_out"), id_column = character(), seed = 260915L, n_x = 2L, n_y = 2L,
  buffer = 0, location_column = character())
smf_time_cv(data, time, initial, assess = 1L, skip = 0L, cumulative = TRUE,
  id_column = character(), seed = 260915L)
smf_trace_features(result)
smf_validate_bootstrap_design(data, spec, design = smf_design_spec(), override = FALSE)
smf_validate_resampling_design(data, spec, design = smf_design_spec(), override = FALSE)
smf_vfold_cv(data, v = 5L, repeats = 1L, strata = character(), id_column = character(),
  seed = 260915L)
}
\arguments{
\item{result}{sciModelFlowR result object returned by a fitting, resampling, bootstrap, or explanation function.}
\item{data}{Data frame (or data specification component) the function operates on; see the function list for its role in each function.}
\item{features}{Feature specification component, or names of features to explain/select; empty means the default feature set.}
\item{bins}{Number of bins for calibration or accumulated-local-effects summaries.}
\item{class}{Class label explained or scored; NULL uses the default/positive class handling.}
\item{calibration}{Fitted calibration result, or calibration specification component; NULL when absent.}
\item{probabilities}{Class-probability matrix aligned with truth; columns are class labels.}
\item{outcome}{Name of the outcome/target column.}
\item{spec}{Specification object created by the corresponding smf_*_spec() constructor; see the function list.}
\item{context}{Declared data context (for example training versus assessment); learned operations are restricted to training contexts.}
\item{seed}{Random seed for reproducibility.}
\item{newdata}{New data (matrix/data frame) for Deep Learning prediction or representation application.}
\item{blocks}{Block column name(s) for blocked resampling, or block declaration in a design specification.}
\item{v}{Number of folds; NULL derives it from the number of blocks where applicable.}
\item{id_column}{Name of the row-identifier column; empty when rows are identified by position.}
\item{shuffle}{Whether rows/blocks are shuffled before fold assignment.}
\item{statistic}{Statistic function applied to each resample, or statistic name in a bootstrap specification.}
\item{design}{Scientific design specification created by smf_design_spec(); NULL uses defaults or no declared design, depending on the function.}
\item{override}{Explicitly override a design/resampling safeguard; recorded when used.}
\item{truth}{Observed outcome values aligned with predictions/probabilities.}
\item{training_data}{Optional training data supplied to calibration.}
\item{positive_label}{Label treated as the positive class; NULL uses the default label handling.}
\item{method}{Method name; one of the choices shown in Usage where choices are shown.}
\item{source}{Declared source of calibration data or of an uncertainty statement.}
\item{calibration_prop}{Proportion of data reserved for calibration.}
\item{parameters}{Named list of additional method/backend parameters.}
\item{treatment}{Name(s) of treatment column(s) screened for pseudoreplication.}
\item{new_data}{New data frame to predict, explain, or diagnose.}
\item{reference}{Reference data frame for explanation-domain or counterfactual comparisons.}
\item{target_value}{Target prediction value for counterfactual search.}
\item{target_class}{Target class for counterfactual search.}
\item{threshold}{Threshold value whose meaning depends on the function (decision, correlation, or effect threshold).}
\item{max_candidates}{Maximum number of counterfactual candidates returned.}
\item{dist}{Prediction distribution object created by smf_prediction_distribution() or returned by a probabilistic fit.}
\item{value}{Value at which a distribution is evaluated, or metric value logged, depending on the function.}
\item{level}{Nominal interval/coverage level, between 0 and 1.}
\item{probs}{Probability levels for quantiles or interval summaries.}
\item{n}{Count whose meaning depends on the function (palette size, rows, configurations, or draws); see Usage defaults.}
\item{distribution}{Distribution name, distribution specification component, or prediction distribution object, depending on the function.}
\item{metrics}{List of metric specifications, or metric names to compute.}
\item{methods}{Method names declared in the specification.}
\item{scope}{Explanation scope; one of the choices shown in Usage.}
\item{background}{Background/reference data for explanation, or the declared background source in a specification.}
\item{n_repeats}{Number of repeats (permutation repeats or resampling repeats, depending on the function).}
\item{grid_size}{Number of grid points for partial-dependence or ICE profiles.}
\item{ice_n}{Number of observations used for individual conditional expectation profiles.}
\item{stability_resampling}{Optional resampling declaration for explanation-stability assessment.}
\item{explanations}{List of explanation tables to compare.}
\item{top_k}{Number of top-ranked features compared.}
\item{explain}{Explainability specification component, or NULL when absent.}
\item{resamples}{Resampling collection, or NULL to build resamples from the specification.}
\item{domain}{Name of the domain column defining external validation partitions.}
\item{assessment_values}{Domain values assigned to the external assessment partition.}
\item{feature_spec}{Feature-selection specification created by smf_feature_spec().}
\item{n_features}{Number of features to select; NULL uses the method default.}
\item{supervised}{Whether feature selection is supervised; NULL infers from the method.}
\item{representation}{Representation name/type; one of the choices shown in Usage where choices are shown.}
\item{task}{Task specification created by smf_task_spec(), or task name declared in an architecture/adapter.}
\item{model}{Model specification component, or model object for checkpoint loading, depending on the function.}
\item{x}{Input object, predictor matrix/data frame, or result object, depending on the function; see the function list.}
\item{y}{Outcome vector aligned with x.}
\item{weights}{Optional observation weights.}
\item{groups}{Group column name(s) for group-preserving resampling, or group declaration in a design specification.}
\item{ratio}{Target minority/majority ratio for imbalance handling.}
\item{neighbors}{Number of neighbours used by SMOTE-family imbalance methods.}
\item{times}{Number of Monte Carlo CV repetitions.}
\item{train_prop}{Proportion of rows assigned to training/analysis.}
\item{strata}{Name(s) of stratification column(s); empty means no stratification.}
\item{outer}{Outer resampling specification or outer resamples for nested designs.}
\item{inner}{Inner resampling specification or inner resamples for nested designs.}
\item{probability}{Positive-class probability vector.}
\item{metric}{Metric name or metric specification used for scoring.}
\item{grid}{Threshold grid searched, or whether major grid lines are drawn, depending on the function.}
\item{fit}{Fitted model/result object returned by the corresponding fitting function.}
\item{type}{Type selector; one of the choices shown in Usage where choices are shown.}
\item{payload}{Distribution payload whose structure depends on the declared representation.}
\item{uncertainty}{Uncertainty specification/descriptor component, or NULL when absent.}
\item{capabilities}{Named list of capability flags for a backend or prediction distribution.}
\item{sections}{Report sections declared in the reporting specification.}
\item{formats}{Report format(s) declared in the reporting specification.}
\item{include_manifest}{Whether the reporting specification includes the reproducibility manifest.}
\item{include_warnings}{Whether the reporting specification includes structured warnings.}
\item{nsim}{Number of simulations used by the SHAP adapter.}
\item{coords}{Names of the coordinate columns used for spatial resampling.}
\item{scheme}{Spatial CV scheme; one of the choices shown in Usage.}
\item{n_x}{Number of spatial blocks along the first coordinate.}
\item{n_y}{Number of spatial blocks along the second coordinate.}
\item{buffer}{Spatial buffer distance excluded around assessment locations.}
\item{location_column}{Name of the location column for leave-location-out spatial CV.}
\item{time}{Name of the time column, or time declaration in a design specification.}
\item{initial}{Number of observations in the initial time-series training window.}
\item{assess}{Number of observations in each time-series assessment window.}
\item{skip}{Number of observations skipped between time-series windows.}
\item{cumulative}{Whether time-series training windows expand cumulatively.}
\item{repeats}{Number of CV repeats.}
}
\description{
Grouped documentation for public interfaces introduced in the staged 0.1.0--0.7.0 implementation series: design-aware resampling, bootstrap, feature engineering, supervised and probabilistic modeling, calibration, imbalance handling, explanation, diagnostics, and reporting.

Functions on this page:
\describe{
\item{\code{smf_ale()}}{One-dimensional accumulated local effects for numeric predictors.}
\item{\code{smf_apply_calibration()}}{Apply an estimated calibration model.}
\item{\code{smf_apply_imbalance()}}{Apply class imbalance handling to analysis/training data only.}
\item{\code{smf_apply_representation()}}{Apply a training-fitted PCA or PLS representation to new data.}
\item{\code{smf_available_model_adapters()}}{List supervised adapters implemented by sciModelFlowR.}
\item{\code{smf_blocked_cv()}}{Create blocked cross-validation from declared block columns.}
\item{\code{smf_bootstrap()}}{Bootstrap a statistic with design-aware resampling.}
\item{\code{smf_bootstrap_interval()}}{Compute bootstrap intervals from a BootstrapResult.}
\item{\code{smf_bootstrap_stability()}}{Return bootstrap stability diagnostics versus replicate count.}
\item{\code{smf_build_representation()}}{Fit PCA or PLS representation on a training partition.}
\item{\code{smf_calibrate()}}{Estimate a calibration model without using final test labels.}
\item{\code{smf_calibration_report()}}{Calibration table and expected calibration error.}
\item{\code{smf_calibration_spec()}}{Create a probability calibration specification.}
\item{\code{smf_check_pseudoreplication()}}{Screen a design for obvious pseudoreplication risk.}
\item{\code{smf_counterfactual()}}{Find simple observed-data counterfactual candidates.}
\item{\code{smf_dist_cdf()}}{CDF from a parametric prediction distribution.}
\item{\code{smf_dist_interval()}}{Central distribution interval.}
\item{\code{smf_dist_log_prob()}}{Log probability or log density.}
\item{\code{smf_dist_mean()}}{Distribution mean.}
\item{\code{smf_dist_median()}}{Distribution median.}
\item{\code{smf_dist_quantile()}}{Distribution quantiles.}
\item{\code{smf_dist_sample()}}{Sample from a prediction distribution.}
\item{\code{smf_dist_sd()}}{Distribution standard deviation.}
\item{\code{smf_dist_variance()}}{Distribution variance.}
\item{\code{smf_evaluate_probabilistic()}}{Evaluate probabilistic predictions.}
\item{\code{smf_explain()}}{Unified explainability interface.}
\item{\code{smf_explain_spec()}}{Create an explainability specification.}
\item{\code{smf_explanation_agreement()}}{Compare agreement between explanation tables.}
\item{\code{smf_explanation_domain()}}{Diagnose extrapolation of explanation data relative to a reference set.}
\item{\code{smf_explanation_stability()}}{Quantify permutation-importance stability across design-aware resamples.}
\item{\code{smf_external_split()}}{Create external validation using a declared domain column.}
\item{\code{smf_feature_select_resamples()}}{Fit feature selection separately inside every resampling analysis fold.}
\item{\code{smf_feature_spec()}}{Create a feature-selection or representation specification.}
\item{\code{smf_feature_stability()}}{Return feature-selection stability information.}
\item{\code{smf_fit_model()}}{Fit a standardized supervised-model adapter.}
\item{\code{smf_group_vfold_cv()}}{Create group-preserving V-fold cross-validation.}
\item{\code{smf_ice()}}{Individual conditional expectation profiles.}
\item{\code{smf_imbalance_spec()}}{Create a fold-safe class-imbalance specification.}
\item{\code{smf_local_explain()}}{Local perturbation explanation for one or more observations.}
\item{\code{smf_make_resampler()}}{Build a design-aware resampling collection from ResamplingSpec.}
\item{\code{smf_monte_carlo_cv()}}{Create Monte Carlo cross-validation.}
\item{\code{smf_nested_resampler()}}{Create nested resampling with explicit outer and inner specifications.}
\item{\code{smf_optimize_threshold()}}{Optimize a binary probability threshold using calibration/validation data.}
\item{\code{smf_pdp()}}{Partial dependence profile.}
\item{\code{smf_permutation_importance()}}{Model-agnostic permutation importance on held-out or explicitly supplied evaluation data.}
\item{\code{smf_predict_distribution()}}{Convert model predictions to the stable PredictionDistribution contract.}
\item{\code{smf_predict_model()}}{Predict through a standardized supervised-model adapter.}
\item{\code{smf_prediction_distribution()}}{Construct a package-native prediction distribution.}
\item{\code{smf_reporting_spec()}}{Create the minimal reporting specification introduced in 0.3.0.}
\item{\code{smf_resample_experiment()}}{Fit a supervised experiment independently across design-aware resamples.}
\item{\code{smf_resample_manifest()}}{Export all manifests in a resampling collection.}
\item{\code{smf_select_features()}}{Select features within an explicit training context.}
\item{\code{smf_shap()}}{Optional SHAP adapter using fastshap.}
\item{\code{smf_spatial_cv()}}{Create spatial block, cluster, buffered, or leave-location-out CV.}
\item{\code{smf_time_cv()}}{Create expanding or sliding time-series validation.}
\item{\code{smf_trace_features()}}{Trace engineered features back to source variables when mapping exists.}
\item{\code{smf_validate_bootstrap_design()}}{Validate bootstrap unit against declared dependence.}
\item{\code{smf_validate_resampling_design()}}{Validate compatibility between scientific design and resampling geometry.}
\item{\code{smf_vfold_cv()}}{Create ordinary, repeated, or stratified V-fold cross-validation.}
}
}
\details{
Managed operations preserve the package's training/assessment boundaries: learned preprocessing, feature selection, calibration, and imbalance handling are fitted on analysis/training data only. Optional adapters (for example SHAP via fastshap) require their package to be installed and fail explicitly when it is absent. Detailed scientific usage, assumptions, and failure modes are provided in the versioned vignettes.

This is a grouped reference page: Usage shows the exact signature of every function listed, and Arguments is the union of their parameters. Where a parameter name is reused, its description covers the common meaning and the function title above states its role in that function. Defaults are shown in Usage; choices shown as c(...) are matched against the first choice unless the function documents otherwise.
}
\value{Function-specific package-native specification, resampling-collection, result, table, prediction-distribution, diagnostic, or plotting objects, as named in the function list below.}
\seealso{\link{smf_core_api}, \link{smf_tuning_api}, \link{bayesian-conformal-070}, \link{smf_graphics_bootstrap}}
\examples{
set.seed(1)
dat <- data.frame(id = 1:60, x = rnorm(60), z = rnorm(60))
dat$y <- 1 + 2 * dat$x + rnorm(60)
smf_vfold_cv(dat, v = 4L, id_column = "id")
boot <- smf_bootstrap(dat, smf_bootstrap_spec(n_resamples = 49L),
                      function(d) c(mean_y = mean(d$y)))
smf_bootstrap_interval(boot)
truth <- factor(rep(c("a", "b"), each = 30))
probs <- cbind(a = runif(60, 0.1, 0.9)); probs <- cbind(probs, b = 1 - probs[, 1])
smf_calibration_report(truth, probs)
dist <- smf_prediction_distribution("parametric",
  payload = list(distribution = "normal", mean = 0, sd = 1))
smf_dist_mean(dist)
smf_dist_quantile(dist, c(0.025, 0.975))
head(smf_available_model_adapters())
}
\keyword{models}
