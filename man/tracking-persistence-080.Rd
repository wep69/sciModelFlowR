\name{tracking-persistence-080}
\alias{tracking-persistence-080}
\alias{smf_tracking_spec}
\alias{smf_tracker_local}
\alias{smf_tracker_mlflow}
\alias{smf_start_run}
\alias{smf_log_metric}
\alias{smf_log_params}
\alias{smf_log_artifact}
\alias{smf_log_result}
\alias{smf_end_run}
\alias{smf_list_runs}
\alias{smf_get_run}
\alias{smf_persistence_spec}
\alias{smf_deployment_spec}
\alias{smf_scalability_spec}
\alias{smf_save_bundle}
\alias{smf_validate_bundle}
\alias{smf_load_bundle}
\alias{smf_predict_bundle}
\alias{smf_bundle_info}
\alias{smf_hardware_info}
\alias{smf_chunk_plan}
\alias{smf_data_iterator}
\alias{smf_iterator_next}
\alias{smf_iterator_reset}
\alias{smf_map_iterator}
\alias{smf_batch_predict}
\alias{smf_pins_publish_bundle}
\alias{smf_pins_fetch_bundle}
\alias{smf_vetiver_model}
\alias{smf_vetiver_pin_write}
\alias{smf_write_plumber}
\alias{smf_export_onnx}
\title{Tracking, safe persistence, deployment, and scalable inference}
\usage{
smf_tracking_spec(provider = c("local", "none", "mlflow"), uri = character(),
  experiment = "default", tags = list(), artifact_mode = c("copy", "reference"),
  parameters = list())
smf_tracker_local(path, experiment = "default", tags = list())
smf_tracker_mlflow(uri = character(), experiment = "default", tags = list())
smf_start_run(tracker, run_name = character(), tags = list(),
  resume_run_id = character())
smf_log_metric(run, key, value, step = 0L, timestamp = NULL)
smf_log_params(run, params)
smf_log_artifact(run, file, name = basename(file))
smf_log_result(run, result)
smf_end_run(run, status = c("finished", "failed", "interrupted"), message = character())
smf_list_runs(tracker)
smf_get_run(tracker, run_id)
smf_persistence_spec(schema_version = .smf_bundle_schema_version,
  mode = c("safe_preferred", "portable_only", "opaque_allowed"), checksum = "sha256",
  trusted_required = TRUE, parameters = list())
smf_deployment_spec(adapter = c("local", "none", "pins", "vetiver", "onnx"),
  strict_schema = TRUE, batch_size = 1000L, parameters = list())
smf_scalability_spec(chunk_size = 1000L, workers = 1L, execution = c("sequential",
  "parallel"), checkpoint_every = 1L, parameters = list())
smf_save_bundle(result, path, mode = c("auto", "portable", "opaque"), overwrite = FALSE)
smf_validate_bundle(path, strict = TRUE)
smf_load_bundle(path, trusted = FALSE)
smf_predict_bundle(bundle, new_data, strict_schema = TRUE, type = c("auto", "response",
  "prob"))
smf_bundle_info(path)
smf_hardware_info()
smf_chunk_plan(n, chunk_size = 1000L)
smf_data_iterator(data, chunk_size = 1000L)
smf_iterator_next(iterator)
smf_iterator_reset(iterator)
smf_map_iterator(iterator, FUN, ..., reset = TRUE)
smf_batch_predict(object, new_data, batch_size = 1000L, workers = 1L,
  strict_schema = TRUE, checkpoint_dir = NULL, resume = FALSE)
smf_pins_publish_bundle(board, bundle_path, name, tags = character(), ...)
smf_pins_fetch_bundle(board, name, version = NULL,
  destination = tempfile(fileext = ".zip"), ...)
smf_vetiver_model(result, model_name, prototype_data)
smf_vetiver_pin_write(board, result, model_name, prototype_data, check_renv = FALSE,
  ...)
smf_write_plumber(bundle_path, file = "plumber.R", trusted = FALSE)
smf_export_onnx(result, file, exporter = NULL)
}
\arguments{
\item{provider}{Tracking provider name; one of the choices shown in Usage.}
\item{uri}{Tracking server URI; empty for the local provider.}
\item{experiment}{Experiment name recorded by the tracker.}
\item{tags}{Named list or character vector of tags recorded with the run/bundle.}
\item{artifact_mode}{How tracked artifacts are stored: copied or referenced.}
\item{parameters}{Named list of additional method/backend parameters.}
\item{path}{File or directory path; NULL uses the packaged/default location where applicable.}
\item{tracker}{Tracker object created by smf_tracker_local() or smf_tracker_mlflow().}
\item{run_name}{Optional name for the tracked run.}
\item{resume_run_id}{Identifier of a tracked run to resume; empty starts a new run.}
\item{run}{Tracked run object returned by smf_start_run().}
\item{key}{Metric key/name logged to a tracked run.}
\item{value}{Value at which a distribution is evaluated, or metric value logged, depending on the function.}
\item{step}{Step index recorded with a logged metric.}
\item{timestamp}{Timestamp recorded with a logged metric; NULL uses the current time.}
\item{params}{Named list of parameters logged to a tracked run.}
\item{file}{File path to write or log, or NULL to return the object without writing.}
\item{name}{Name of the backend, metric, dataset, artifact, or pinned bundle, depending on the function.}
\item{result}{sciModelFlowR result object returned by a fitting, resampling, bootstrap, or explanation function.}
\item{status}{Run status or backend status; one of the choices shown in Usage.}
\item{message}{Warning or run-status message text.}
\item{run_id}{Identifier of a tracked run.}
\item{schema_version}{Bundle schema version declared in the persistence specification.}
\item{mode}{Mode name; one of the choices shown in Usage where choices are shown.}
\item{checksum}{Checksum algorithm declared for bundle persistence.}
\item{trusted_required}{Whether loading opaque bundles requires an explicit trust declaration.}
\item{adapter}{Deployment adapter name; one of the choices shown in Usage.}
\item{strict_schema}{Whether the input schema is enforced strictly at prediction/deployment.}
\item{batch_size}{Number of observations per batch (training or prediction).}
\item{chunk_size}{Number of rows per chunk.}
\item{workers}{Number of parallel workers declared for scalable inference.}
\item{execution}{Execution mode for scalable inference; one of the choices shown in Usage.}
\item{checkpoint_every}{Checkpoint frequency, in chunks.}
\item{overwrite}{Whether an existing registration or bundle file may be overwritten.}
\item{strict}{Whether bundle validation is strict.}
\item{trusted}{Explicit trust declaration required before deserializing opaque state.}
\item{bundle}{Loaded inference bundle returned by smf_load_bundle().}
\item{new_data}{New data frame to predict, explain, or diagnose.}
\item{type}{Type selector; one of the choices shown in Usage where choices are shown.}
\item{n}{Count whose meaning depends on the function (palette size, rows, configurations, or draws); see Usage defaults.}
\item{data}{Data frame (or data specification component) the function operates on; see the function list for its role in each function.}
\item{iterator}{Data iterator created by smf_data_iterator().}
\item{FUN}{Function applied to each iterator chunk.}
\item{...}{Additional arguments passed to methods or to the underlying backend/adapter, as applicable to the function.}
\item{reset}{Whether the iterator is reset before mapping over chunks.}
\item{object}{Result, fit, or adapter object the function operates on.}
\item{checkpoint_dir}{Optional directory for resumable batch-prediction checkpoints.}
\item{resume}{Whether batch prediction resumes from existing checkpoints.}
\item{board}{Optional pins board object supplied by the user.}
\item{bundle_path}{Path to a saved inference bundle file.}
\item{version}{Pinned bundle version; NULL fetches the latest.}
\item{destination}{Destination file path for the downloaded bundle archive.}
\item{model_name}{Name recorded for the deployed/vetiver model.}
\item{prototype_data}{Prototype data frame declaring the deployment input schema.}
\item{check_renv}{Whether the vetiver adapter checks the renv environment.}
\item{exporter}{Optional user-supplied ONNX exporter function; NULL means no certified exporter is assumed.}
}
\description{
Version 0.8.0 APIs for local and optional MLflow tracking, checksum-verified inference bundles, explicit trust boundaries for opaque serialization, optional pins/vetiver deployment adapters, hardware provenance, deterministic batch prediction, resumable checkpoints, and iterator-based processing.

Functions on this page:
\describe{
\item{\code{smf_tracking_spec()}}{Create a tracking specification.}
\item{\code{smf_tracker_local()}}{Create a local experiment tracker.}
\item{\code{smf_tracker_mlflow()}}{Create an optional MLflow tracker specification.}
\item{\code{smf_start_run()}}{Start or resume a tracked run.}
\item{\code{smf_log_metric()}}{Log one metric to a tracked run.}
\item{\code{smf_log_params()}}{Log named parameters to a tracked run.}
\item{\code{smf_log_artifact()}}{Log a file artifact to a tracked run.}
\item{\code{smf_log_result()}}{Log a sciModelFlowR result to a tracked run.}
\item{\code{smf_end_run()}}{End a tracked run.}
\item{\code{smf_list_runs()}}{List local tracked runs.}
\item{\code{smf_get_run()}}{Retrieve one local tracked run.}
\item{\code{smf_persistence_spec()}}{Create a persistence specification.}
\item{\code{smf_deployment_spec()}}{Create a deployment specification.}
\item{\code{smf_scalability_spec()}}{Create a scalability specification.}
\item{\code{smf_save_bundle()}}{Save a validated inference bundle.}
\item{\code{smf_validate_bundle()}}{Validate bundle checksums and compatibility before loading.}
\item{\code{smf_load_bundle()}}{Load an inference bundle after checksum and trust checks.}
\item{\code{smf_predict_bundle()}}{Predict from a loaded inference bundle.}
\item{\code{smf_bundle_info()}}{Return concise bundle metadata without loading model state.}
\item{\code{smf_hardware_info()}}{Return reproducibility-relevant hardware information.}
\item{\code{smf_chunk_plan()}}{Plan deterministic row batches.}
\item{\code{smf_data_iterator()}}{Create a resettable data-frame iterator.}
\item{\code{smf_iterator_next()}}{Read the next iterator chunk.}
\item{\code{smf_iterator_reset()}}{Reset an iterator to its first chunk.}
\item{\code{smf_map_iterator()}}{Apply a function to iterator chunks.}
\item{\code{smf_batch_predict()}}{Predict large in-memory data in deterministic batches with optional resume.}
\item{\code{smf_pins_publish_bundle()}}{Publish an inference bundle to an optional pins board.}
\item{\code{smf_pins_fetch_bundle()}}{Download a pinned bundle archive without loading it.}
\item{\code{smf_vetiver_model()}}{Create a vetiver model only when inference semantics are preserved.}
\item{\code{smf_vetiver_pin_write()}}{Write a compatible result to a vetiver/pins model board.}
\item{\code{smf_write_plumber()}}{Write a minimal Plumber deployment file for a sciModelFlowR bundle.}
\item{\code{smf_export_onnx()}}{Guarded ONNX export hook for compatible backends.}
}
}
\details{
Portable safe-state export is intentionally limited to fitted pipelines whose semantics can be represented without opaque R serialization. Opaque bundles are checksum-verified but require explicit trusted = TRUE before deserialization. Optional integrations (MLflow, pins, vetiver, ONNX export) never block the local core path and fail explicitly when their package or a certified exporter is absent; ONNX export has no package-native certified exporter and requires an explicit user-supplied exporter. Examples write only inside tempdir().

This is a grouped reference page: Usage shows the exact signature of every function listed, and Arguments is the union of their parameters. Where a parameter name is reused, its description covers the common meaning and the function title above states its role in that function. Defaults are shown in Usage; choices shown as c(...) are matched against the first choice unless the function documents otherwise.
}
\value{Package-native specification, tracker, run, bundle, validation, iterator, or batch-prediction objects as appropriate; smf_list_runs() returns a data frame and smf_hardware_info()/smf_bundle_info()/smf_chunk_plan() return lists.}
\seealso{\link{smf_core_api}, \link{deep-learning-060}, \link{reporting-090}}
\examples{
tracker <- smf_tracker_local(file.path(tempdir(), "smf-demo-track"),
                             "demo")
run <- smf_start_run(tracker)
run <- smf_log_metric(run, "rmse", 0.5)
run <- smf_log_params(run, list(alpha = 0.1))
run <- smf_end_run(run, "finished")
smf_list_runs(tracker)
set.seed(1)
dat <- data.frame(id = 1:60, x = rnorm(60)); dat$y <- 1 + 2 * dat$x + rnorm(60)
spec <- smf_experiment_spec(
  task = smf_task_spec("regression", "y"),
  data = smf_data_spec("y", predictors = "x", id_column = "id"),
  model = smf_model_spec("linear_regression"))
fit <- smf_fit_experiment(spec, dat)
bundle <- file.path(tempdir(), "smf-demo-bundle.zip")
smf_save_bundle(fit, bundle, overwrite = TRUE)
smf_bundle_info(bundle)
smf_validate_bundle(bundle)
loaded <- smf_load_bundle(bundle)
head(smf_predict_bundle(loaded, dat))
smf_chunk_plan(10L, chunk_size = 3L)
}
\keyword{models}
