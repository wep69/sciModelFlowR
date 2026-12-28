\name{external-validation-090}
\alias{external-validation-090}
\alias{smf_external_validate}
\alias{smf_compare_validation_domains}
\title{Protected external validation}
\usage{
smf_external_validate(result, external_data, domain_name = "external", metrics = NULL,
  truth = NULL, id_column = NULL)
smf_compare_validation_domains(internal_result, external_result)
}
\arguments{
\item{result}{sciModelFlowR result object returned by a fitting, resampling, bootstrap, or explanation function.}
\item{external_data}{Protected external-domain data frame; rows must not overlap development rows.}
\item{domain_name}{Label recorded for the external validation domain.}
\item{metrics}{List of metric specifications, or metric names to compute.}
\item{truth}{Observed outcome values aligned with predictions/probabilities.}
\item{id_column}{Name of the row-identifier column; empty when rows are identified by position.}
\item{internal_result}{Internal (development) result compared with external validation.}
\item{external_result}{External validation result to compare against the internal result.}
}
\description{
Applies a frozen fitted workflow to a protected external domain without refitting preprocessing, features, model, or calibration.

Functions on this page:
\describe{
\item{\code{smf_external_validate()}}{Protected external-domain validation without refitting.}
\item{\code{smf_compare_validation_domains()}}{Compare internal and external validation domains.}
}
}
\details{
External-domain labels are used only for evaluation. Predictor-support diagnostics and structured warnings are retained separately from internal development evidence. External rows must not overlap development rows; overlapping row identifiers are rejected.

This is a grouped reference page: Usage shows the exact signature of every function listed, and Arguments is the union of their parameters. Where a parameter name is reused, its description covers the common meaning and the function title above states its role in that function. Defaults are shown in Usage; choices shown as c(...) are matched against the first choice unless the function documents otherwise.
}
\value{smf_external_validate() returns an S7 ExternalValidationResult; smf_compare_validation_domains() returns a list comparing internal and external evidence without pooling them.}
\seealso{\link{smf_core_api}, \link{reporting-090}, \link{additional-api-070}}
\examples{
set.seed(1)
dat <- data.frame(id = 1:60, x = rnorm(60), z = rnorm(60))
dat$y <- 1 + 2 * dat$x + rnorm(60)
spec <- smf_experiment_spec(
  task = smf_task_spec("regression", "y"),
  data = smf_data_spec("y", predictors = c("x", "z"), id_column = "id"),
  model = smf_model_spec("linear_regression"))
fit <- smf_fit_experiment(spec, dat)
ext <- data.frame(id = 101:120, x = rnorm(20), z = rnorm(20))
ext$y <- 1 + 2 * ext$x + rnorm(20)
ev <- smf_external_validate(fit, ext, domain_name = "site_b")
smf_compare_validation_domains(fit, ev)
}
\keyword{models}
