\name{smf_core_api}
\alias{smf_core_api}
\alias{smf_apply_preprocessor}
\alias{smf_audit_data}
\alias{smf_backend_capabilities}
\alias{smf_backend_object}
\alias{smf_bayesian_spec}
\alias{smf_bootstrap_spec}
\alias{smf_capabilities}
\alias{smf_data_hash}
\alias{smf_data_spec}
\alias{smf_dataset_card}
\alias{smf_design_spec}
\alias{smf_design_summary}
\alias{smf_detect_leakage}
\alias{smf_diagnose}
\alias{smf_dl_spec}
\alias{smf_doctor}
\alias{smf_evaluate}
\alias{smf_experiment_spec}
\alias{smf_fit_experiment}
\alias{smf_fit_preprocessor}
\alias{smf_from_json}
\alias{smf_from_list}
\alias{smf_hash}
\alias{smf_holdout_split}
\alias{smf_import_split_manifest}
\alias{smf_list_datasets}
\alias{smf_load_dataset}
\alias{smf_manifest}
\alias{smf_metric_spec}
\alias{smf_missingness_report}
\alias{smf_model_spec}
\alias{smf_plot}
\alias{smf_predict}
\alias{smf_preprocess_provenance}
\alias{smf_preprocess_spec}
\alias{smf_probabilistic_spec}
\alias{smf_register_backend}
\alias{smf_report}
\alias{smf_reproducibility_spec}
\alias{smf_require_capability}
\alias{smf_resampling_spec}
\alias{smf_rng_info}
\alias{smf_run_gold_validation}
\alias{smf_save_manifest}
\alias{smf_spec_hash}
\alias{smf_split_manifest}
\alias{smf_task_spec}
\alias{smf_to_json}
\alias{smf_to_list}
\alias{smf_to_yaml}
\alias{smf_uncertainty_spec}
\alias{smf_validate_design}
\alias{smf_validate_schema}
\alias{smf_validate_split}
\alias{smf_warning_record}
\alias{smf_with_seed}
\title{sciModelFlowR Core Scientific Workflow API}
\usage{
smf_apply_preprocessor(preprocessor, data)
smf_audit_data(data, spec, design = NULL)
smf_backend_capabilities(name)
smf_backend_object(result)
smf_bayesian_spec(inference = c("nuts", "hmc", "mcmc", "vi", "svi", "laplace"),
  priors = list(), chains = 4L, draws = 2000L, warmup = 1000L, target_accept = 0.9,
  seed = 260915L)
smf_bootstrap_spec(method = c("case", "stratified", "residual", "parametric", "wild",
  "cluster", "hierarchical", "moving_block", "stationary_block", "spatial_block"),
  n_resamples = 1999L, sampling_unit = character(), block_length = NULL,
  statistic = "metric", interval = c("percentile", "basic", "bca", "studentized"),
  level = 0.95, seed = 260915L, parameters = list())
smf_capabilities()
smf_data_hash(data, algo = "sha256")
smf_data_spec(target, predictors = character(), id_column = character(),
  units = list(), categorical = character(), numeric = character(),
  missing_codes = list())
smf_dataset_card(name)
smf_design_spec(id_column = character(), group_columns = character(),
  block_columns = character(), repeated_unit = character(), time_column = character(),
  coordinate_columns = character(), external_domain_column = character(),
  hierarchy = list(), experimental_unit = character(), groups = NULL, blocks = NULL,
  time = NULL, coordinates = NULL)
smf_design_summary(data, design)
smf_detect_leakage(data, spec, design = NULL)
smf_diagnose(result)
smf_dl_spec(architecture = character(), trainer = "torch", optimizer = "adam",
  scheduler = character(), precision = "float32", device = "auto", epochs = 100L,
  batch_size = 32L, seed = 260915L)
smf_doctor()
smf_evaluate(truth, estimate, metrics = list(smf_metric_spec("rmse")),
  positive_label = NULL, threshold = 0.5)
smf_experiment_spec(task, data, design = smf_design_spec(),
  preprocessing = smf_preprocess_spec(), resampling = smf_resampling_spec(), model,
  metrics = list(smf_metric_spec("rmse")), features = NULL, bootstrap = NULL,
  probabilistic = NULL, calibration = NULL, imbalance = NULL, tuning = NULL,
  benchmark = NULL, explain = NULL, reporting = smf_reporting_spec(), bayesian = NULL,
  deep_learning = NULL, conformal = NULL, uncertainty = NULL, tracking = NULL,
  persistence = NULL, deployment = NULL, scalability = NULL,
  reproducibility = smf_reproducibility_spec())
smf_fit_experiment(spec, data, split = NULL, calibration_data = NULL)
smf_fit_preprocessor(data, spec, data_spec, role = c("training", "test", "validation"))
smf_from_json(x)
smf_from_list(x)
smf_hash(x, algo = "sha256")
smf_holdout_split(data, train_prop = 0.8, strata = character(),
  id_column = character(), seed = 260915L)
smf_import_split_manifest(data, manifest, id_column)
smf_list_datasets()
smf_load_dataset(name)
smf_manifest(x)
smf_metric_spec(name, direction = NULL, aggregation = "mean",
  decision_role = "evaluation")
smf_missingness_report(data)
smf_model_spec(family, engine = "stats", parameters = list(), seed = 260915L)
smf_plot(result, type = c("observed_predicted", "residuals", "calibration"))
smf_predict(result, new_data)
smf_preprocess_provenance(preprocessor)
smf_preprocess_spec(impute_numeric = c("none", "mean", "median"), center = FALSE,
  scale = FALSE, one_hot = TRUE, transformations = list())
smf_probabilistic_spec(distribution = character(), quantiles = numeric(),
  objective = character(), scores = character())
smf_register_backend(name, capabilities = .smf_capability_defaults(),
  status = c("validated", "core", "advanced", "experimental", "quarantined",
  "unavailable"), package = character(), validation_tier = 1L, overwrite = FALSE)
smf_report(result, spec = NULL, external_validation = NULL, file = NULL,
  title = "sciModelFlowR scientific analysis", format = c("object", "markdown",
  "quarto", "html", "pdf", "docx", "latex"))
smf_reproducibility_spec(seed = 260915L, determinism = "seed_deterministic_cpu",
  hash_data = TRUE, capture_environment = TRUE)
smf_require_capability(name, capability)
smf_resampling_spec(method = c("holdout", "stratified_holdout", "external", "kfold",
  "repeated_kfold", "group", "blocked", "time_series", "spatial", "nested",
  "monte_carlo"), train_prop = 0.8, strata = character(), n_splits = 5L,
  n_repeats = 1L, seed = 260915L, inner = NULL, parameters = list())
smf_rng_info()
smf_run_gold_validation(stop_on_failure = FALSE)
smf_save_manifest(x, file)
smf_spec_hash(spec)
smf_split_manifest(split)
smf_task_spec(kind = "regression", target, positive_label = NULL,
  objective = character())
smf_to_json(x, pretty = TRUE)
smf_to_list(x)
smf_to_yaml(x)
smf_uncertainty_spec(target = "prediction", methods = character(), level = 0.95)
smf_validate_design(data, design, resampling = NULL)
smf_validate_schema(data, spec)
smf_validate_split(split, n = NULL)
smf_warning_record(code, message, severity = c("warning", "info", "high", "blocking"),
  evidence = list(), suggested_action = character(), override_allowed = TRUE)
smf_with_seed(seed, code)
}
\arguments{
\item{preprocessor}{Fitted preprocessor returned by smf_fit_preprocessor().}
\item{data}{Data frame (or data specification component) the function operates on; see the function list for its role in each function.}
\item{spec}{Specification object created by the corresponding smf_*_spec() constructor; see the function list.}
\item{design}{Scientific design specification created by smf_design_spec(); NULL uses defaults or no declared design, depending on the function.}
\item{name}{Name of the backend, metric, dataset, artifact, or pinned bundle, depending on the function.}
\item{result}{sciModelFlowR result object returned by a fitting, resampling, bootstrap, or explanation function.}
\item{inference}{Declared Bayesian inference method; one of the choices shown in Usage.}
\item{priors}{Named list of prior settings; semantics depend on the backend (see smf_bayes_prior()).}
\item{chains}{Number of MCMC chains declared in the Bayesian specification.}
\item{draws}{Number of posterior or Monte Carlo draws.}
\item{warmup}{Number of warmup iterations declared in the Bayesian specification.}
\item{target_accept}{Target acceptance probability declared for NUTS/HMC.}
\item{seed}{Random seed for reproducibility.}
\item{method}{Method name; one of the choices shown in Usage where choices are shown.}
\item{n_resamples}{Number of bootstrap resamples.}
\item{sampling_unit}{Name of the bootstrap sampling-unit column; empty resamples rows.}
\item{block_length}{Block length for block bootstrap schemes; NULL uses the default.}
\item{statistic}{Statistic function applied to each resample, or statistic name in a bootstrap specification.}
\item{interval}{Bootstrap interval type; one of the choices shown in Usage.}
\item{level}{Nominal interval/coverage level, between 0 and 1.}
\item{parameters}{Named list of additional method/backend parameters.}
\item{algo}{Hash algorithm name passed to the digest backend.}
\item{target}{Target/outcome column name, or declared uncertainty target, depending on the function.}
\item{predictors}{Names of predictor columns.}
\item{id_column}{Name of the row-identifier column; empty when rows are identified by position.}
\item{units}{Named list of declared measurement units per column.}
\item{categorical}{Names of categorical predictor columns.}
\item{numeric}{Names of numeric predictor columns.}
\item{missing_codes}{Named list of declared missing-value codes per column.}
\item{group_columns}{Names of grouping columns in the declared design.}
\item{block_columns}{Names of blocking columns in the declared design.}
\item{repeated_unit}{Name of the repeated-measurement unit column in the declared design.}
\item{time_column}{Name of the time column in the declared design.}
\item{coordinate_columns}{Names of spatial coordinate columns in the declared design.}
\item{external_domain_column}{Name of the external-domain column in the declared design.}
\item{hierarchy}{Declared hierarchical structure of the design, as a list.}
\item{experimental_unit}{Name(s) of the experimental-unit column(s) in the declared design.}
\item{groups}{Group column name(s) for group-preserving resampling, or group declaration in a design specification.}
\item{blocks}{Block column name(s) for blocked resampling, or block declaration in a design specification.}
\item{time}{Name of the time column, or time declaration in a design specification.}
\item{coordinates}{Coordinate declaration in a design specification; NULL when absent.}
\item{architecture}{Deep Learning architecture declaration, architecture name, or NULL for the default declaration, depending on the function.}
\item{trainer}{Deep Learning trainer/backend name declared in the specification.}
\item{optimizer}{Optimizer name or optimizer declaration created by smf_dl_optimizer().}
\item{scheduler}{Scheduler name or scheduler declaration created by smf_dl_scheduler().}
\item{precision}{Numeric precision policy or name (for example float32, mixed16).}
\item{device}{Compute device policy or name (for example auto, cpu, cuda).}
\item{epochs}{Number of training epochs declared or executed.}
\item{batch_size}{Number of observations per batch (training or prediction).}
\item{truth}{Observed outcome values aligned with predictions/probabilities.}
\item{estimate}{Estimated values aligned with truth.}
\item{metrics}{List of metric specifications, or metric names to compute.}
\item{positive_label}{Label treated as the positive class; NULL uses the default label handling.}
\item{threshold}{Threshold value whose meaning depends on the function (decision, correlation, or effect threshold).}
\item{task}{Task specification created by smf_task_spec(), or task name declared in an architecture/adapter.}
\item{preprocessing}{Preprocessing specification created by smf_preprocess_spec().}
\item{resampling}{Resampling specification created by smf_resampling_spec(), or NULL when absent.}
\item{model}{Model specification component, or model object for checkpoint loading, depending on the function.}
\item{features}{Feature specification component, or names of features to explain/select; empty means the default feature set.}
\item{bootstrap}{Bootstrap specification, or NULL when the component is absent.}
\item{probabilistic}{Probabilistic specification component, or NULL when absent.}
\item{calibration}{Fitted calibration result, or calibration specification component; NULL when absent.}
\item{imbalance}{Imbalance specification component, or NULL when absent.}
\item{tuning}{Tuning specification created by smf_tuning_spec(), or NULL when absent.}
\item{benchmark}{Benchmark specification created by smf_benchmark_spec(), or NULL when absent.}
\item{explain}{Explainability specification component, or NULL when absent.}
\item{reporting}{Reporting specification created by smf_reporting_spec().}
\item{bayesian}{Bayesian specification created by smf_bayesian_spec(), or NULL when the component is absent.}
\item{deep_learning}{Deep Learning specification component, or NULL when absent.}
\item{conformal}{Conformal specification component, or NULL when absent.}
\item{uncertainty}{Uncertainty specification/descriptor component, or NULL when absent.}
\item{tracking}{Tracking specification component, or NULL when absent.}
\item{persistence}{Persistence specification component, or NULL when absent.}
\item{deployment}{Deployment specification component, or NULL when absent.}
\item{scalability}{Scalability specification component, or NULL when absent.}
\item{reproducibility}{Reproducibility specification created by smf_reproducibility_spec().}
\item{split}{Split record created by a splitting function, or NULL to split inside the fit.}
\item{calibration_data}{Optional separate calibration data for fitting.}
\item{data_spec}{Data specification created by smf_data_spec().}
\item{role}{Declared data role; one of the choices shown in Usage.}
\item{x}{Input object, predictor matrix/data frame, or result object, depending on the function; see the function list.}
\item{train_prop}{Proportion of rows assigned to training/analysis.}
\item{strata}{Name(s) of stratification column(s); empty means no stratification.}
\item{manifest}{Split manifest exported by smf_split_manifest().}
\item{direction}{Optimization direction of a metric; NULL uses the metric default.}
\item{aggregation}{How per-resample or per-observation metric values are aggregated.}
\item{decision_role}{Declared role of the metric in decision making.}
\item{family}{Model family name (for example a supervised family or a Bayesian likelihood family).}
\item{engine}{Model engine/backend name declared in the model specification.}
\item{type}{Type selector; one of the choices shown in Usage where choices are shown.}
\item{new_data}{New data frame to predict, explain, or diagnose.}
\item{impute_numeric}{Numeric imputation method; one of the choices shown in Usage.}
\item{center}{Whether numeric predictors are centred during preprocessing.}
\item{scale}{Whether numeric predictors are scaled during preprocessing.}
\item{one_hot}{Whether categorical predictors are one-hot encoded during preprocessing.}
\item{transformations}{Named list of declared preprocessing transformations.}
\item{distribution}{Distribution name, distribution specification component, or prediction distribution object, depending on the function.}
\item{quantiles}{Quantile levels declared in the probabilistic specification.}
\item{objective}{Declared objective name(s) in a task or probabilistic specification.}
\item{scores}{Proper scoring-rule names declared in the probabilistic specification.}
\item{capabilities}{Named list of capability flags for a backend or prediction distribution.}
\item{status}{Run status or backend status; one of the choices shown in Usage.}
\item{package}{Name of the optional backend package.}
\item{validation_tier}{Validation tier recorded for a registered backend.}
\item{overwrite}{Whether an existing registration or bundle file may be overwritten.}
\item{external_validation}{Optional external validation result included in reporting.}
\item{file}{File path to write or log, or NULL to return the object without writing.}
\item{title}{Report title.}
\item{format}{Output format; one of the choices shown in Usage.}
\item{determinism}{Declared determinism policy name.}
\item{hash_data}{Whether data hashing is declared in the reproducibility specification.}
\item{capture_environment}{Whether to capture environment information in the reproducibility specification.}
\item{capability}{Name of the required backend capability.}
\item{n_splits}{Number of resampling splits/folds.}
\item{n_repeats}{Number of repeats (permutation repeats or resampling repeats, depending on the function).}
\item{inner}{Inner resampling specification or inner resamples for nested designs.}
\item{stop_on_failure}{Whether Gold validation stops at the first failure.}
\item{kind}{Task kind (for example regression) or architecture kind, depending on the function.}
\item{pretty}{Whether JSON output is pretty-printed.}
\item{methods}{Method names declared in the specification.}
\item{n}{Count whose meaning depends on the function (palette size, rows, configurations, or draws); see Usage defaults.}
\item{code}{Warning code string, or the R expression/code evaluated under an isolated seed, depending on the function.}
\item{message}{Warning or run-status message text.}
\item{severity}{Structured-warning severity; one of the choices shown in Usage.}
\item{evidence}{Named list of evidence attached to a structured warning record.}
\item{suggested_action}{Suggested corrective action attached to a structured warning.}
\item{override_allowed}{Whether the structured warning may be overridden by the user.}
}
\description{
Construct, validate, audit, fit, diagnose, serialize, and reproduce design-aware scientific workflows. The core API preserves the stable design, leakage, preprocessing, result, and provenance contracts introduced in the foundational releases.

Functions on this page:
\describe{
\item{\code{smf_apply_preprocessor()}}{Apply a fitted preprocessor without refitting it.}
\item{\code{smf_audit_data()}}{Audit data quality and leakage risk.}
\item{\code{smf_backend_capabilities()}}{Return capabilities for one backend.}
\item{\code{smf_backend_object()}}{Explicit escape hatch to the backend-native object.}
\item{\code{smf_bayesian_spec()}}{Create a Bayesian specification.}
\item{\code{smf_bootstrap_spec()}}{Create a bootstrap specification.}
\item{\code{smf_capabilities()}}{List registered backends and status.}
\item{\code{smf_data_hash()}}{Hash data deterministically.}
\item{\code{smf_data_spec()}}{Create a data specification.}
\item{\code{smf_dataset_card()}}{Read a Gold dataset card.}
\item{\code{smf_design_spec()}}{Create a scientific design specification.}
\item{\code{smf_design_summary()}}{Summarize the declared scientific design.}
\item{\code{smf_detect_leakage()}}{Screen predictors for target leakage.}
\item{\code{smf_diagnose()}}{Diagnose an experiment or fit result.}
\item{\code{smf_dl_spec()}}{Create a Deep Learning specification.}
\item{\code{smf_doctor()}}{Inspect the local sciModelFlowR environment.}
\item{\code{smf_evaluate()}}{Evaluate deterministic or probability-based supervised metrics.}
\item{\code{smf_experiment_spec()}}{Compose an experiment specification.}
\item{\code{smf_fit_experiment()}}{Fit a complete managed scientific experiment.}
\item{\code{smf_fit_preprocessor()}}{Fit the 0.1.0 preprocessing state on training data only.}
\item{\code{smf_from_json()}}{Read a package object from JSON.}
\item{\code{smf_from_list()}}{Reconstruct package objects from portable lists.}
\item{\code{smf_hash()}}{Compute a canonical package hash.}
\item{\code{smf_holdout_split()}}{Create a reproducible holdout split.}
\item{\code{smf_import_split_manifest()}}{Recreate a split from stable row IDs.}
\item{\code{smf_list_datasets()}}{List frozen teaching and validation datasets.}
\item{\code{smf_load_dataset()}}{Load a frozen Gold dataset.}
\item{\code{smf_manifest()}}{Build a reproducibility manifest.}
\item{\code{smf_metric_spec()}}{Create a metric specification.}
\item{\code{smf_missingness_report()}}{Summarize missingness.}
\item{\code{smf_model_spec()}}{Create a model specification.}
\item{\code{smf_plot()}}{Create a scientific diagnostic plot.}
\item{\code{smf_predict()}}{Predict from a fitted result using its training-only preprocessing and calibration state.}
\item{\code{smf_preprocess_provenance()}}{Return preprocessing provenance.}
\item{\code{smf_preprocess_spec()}}{Create a preprocessing specification.}
\item{\code{smf_probabilistic_spec()}}{Create a probabilistic-model specification.}
\item{\code{smf_register_backend()}}{Register a backend capability record.}
\item{\code{smf_report()}}{Create a scientific report artifact.}
\item{\code{smf_reproducibility_spec()}}{Create a reproducibility specification.}
\item{\code{smf_require_capability()}}{Require one backend capability.}
\item{\code{smf_resampling_spec()}}{Create a resampling specification.}
\item{\code{smf_rng_info()}}{Return current RNG information.}
\item{\code{smf_run_gold_validation()}}{Validate frozen Gold hashes and basic invariants.}
\item{\code{smf_save_manifest()}}{Save a run manifest as JSON or YAML.}
\item{\code{smf_spec_hash()}}{Hash an experiment specification.}
\item{\code{smf_split_manifest()}}{Export a split manifest.}
\item{\code{smf_task_spec()}}{Create a task specification.}
\item{\code{smf_to_json()}}{Serialize to JSON.}
\item{\code{smf_to_list()}}{Convert package objects to portable lists.}
\item{\code{smf_to_yaml()}}{Serialize to YAML.}
\item{\code{smf_uncertainty_spec()}}{Create an uncertainty specification.}
\item{\code{smf_validate_design()}}{Validate a scientific design declaration.}
\item{\code{smf_validate_schema()}}{Validate data against a DataSpec.}
\item{\code{smf_validate_split()}}{Validate a split record.}
\item{\code{smf_warning_record()}}{Create a structured scientific warning record.}
\item{\code{smf_with_seed()}}{Execute code under an isolated seed.}
}
}
\details{
The public API is organized around explicit scientific specifications. Data roles and design are declared before validation and model fitting. Managed preprocessing is fitted on training observations only. Heavy machine-learning, Bayesian, and Deep-Learning backends are optional and are not loaded by the core. See the package vignettes for complete workflows, assumptions, failure modes, and release scope.

This is a grouped reference page: Usage shows the exact signature of every function listed, and Arguments is the union of their parameters. Where a parameter name is reused, its description covers the common meaning and the function title above states its role in that function. Defaults are shown in Usage; choices shown as c(...) are matched against the first choice unless the function documents otherwise.
}
\value{Constructors return S7 specification objects. Audit, split, fit, diagnostic, and manifest functions return package-native result objects or portable data structures, as named in the function list below.}
\seealso{\link{additional-api-070}, \link{smf_tuning_api}, \link{smf_table}, \code{vignette("v01-foundations-to-advanced-scientific-modeling", package = "sciModelFlowR")}}
\examples{
set.seed(1)
dat <- data.frame(id = 1:60, x = rnorm(60), z = rnorm(60))
dat$y <- 1 + 2 * dat$x + rnorm(60)
ds <- smf_data_spec("y", predictors = c("x", "z"), id_column = "id")
smf_audit_data(dat, ds)
smf_missingness_report(dat)
split <- smf_holdout_split(dat, id_column = "id")
smf_split_manifest(split)
spec <- smf_experiment_spec(
  task = smf_task_spec("regression", "y"), data = ds,
  model = smf_model_spec("linear_regression"))
fit <- smf_fit_experiment(spec, dat)
head(smf_predict(fit, dat))
smf_evaluate(dat$y, smf_predict(fit, dat))
smf_hash(dat)
smf_with_seed(42L, rnorm(2))
}
\keyword{models}
