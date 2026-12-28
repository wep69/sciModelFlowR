\name{reporting-090}
\alias{reporting-090}
\alias{smf_publication_table}
\alias{smf_publication_plot}
\alias{smf_reporting_checklist}
\title{Publication reporting helpers}
\usage{
smf_publication_table(result, component = c("metrics", "predictions", "diagnostics",
  "audit", "manifest", "external_validation"), digits = 3L, format = c("data.frame",
  "markdown", "csv", "parquet"), file = NULL)
smf_publication_plot(result, type = c("observed_predicted", "residuals",
  "calibration"), show_data = TRUE)
smf_reporting_checklist(result, external_validation = NULL)
}
\arguments{
\item{result}{sciModelFlowR result object returned by a fitting, resampling, bootstrap, or explanation function.}
\item{component}{Result component to tabulate or plot; NULL or one of the choices shown in Usage, depending on the function.}
\item{digits}{Rounding digits for numeric columns.}
\item{format}{Output format; one of the choices shown in Usage.}
\item{file}{File path to write or log, or NULL to return the object without writing.}
\item{type}{Type selector; one of the choices shown in Usage where choices are shown.}
\item{show_data}{Whether observed data are drawn in the publication plot.}
\item{external_validation}{Optional external validation result included in reporting.}
}
\description{
Produces reusable scientific tables, figures, and a minimum reporting checklist without changing fitted estimates.

Functions on this page:
\describe{
\item{\code{smf_publication_table()}}{Create a publication-oriented table.}
\item{\code{smf_publication_plot()}}{Create a publication-oriented plot while retaining observed data where appropriate.}
\item{\code{smf_reporting_checklist()}}{Minimum scientific reporting checklist.}
}
}
\details{
Reporting helpers only reformat stored result components; they never refit models or alter estimates. Uncertainty is labelled when interval columns exist and its absence is declared otherwise. Optional export formats may require their writer package and fail explicitly when it is absent.

This is a grouped reference page: Usage shows the exact signature of every function listed, and Arguments is the union of their parameters. Where a parameter name is reused, its description covers the common meaning and the function title above states its role in that function. Defaults are shown in Usage; choices shown as c(...) are matched against the first choice unless the function documents otherwise.
}
\value{smf_publication_table() returns a data frame or rendered table text (or writes file); smf_publication_plot() returns a ggplot object; smf_reporting_checklist() returns a data frame checklist.}
\seealso{\link{smf_table}, \link{smf_graphics_bootstrap}, \link{external-validation-090}}
\examples{
set.seed(1)
dat <- data.frame(id = 1:60, x = rnorm(60), z = rnorm(60))
dat$y <- 1 + 2 * dat$x + rnorm(60)
spec <- smf_experiment_spec(
  task = smf_task_spec("regression", "y"),
  data = smf_data_spec("y", predictors = c("x", "z"), id_column = "id"),
  model = smf_model_spec("linear_regression"))
fit <- smf_fit_experiment(spec, dat)
smf_publication_table(fit, component = "metrics")
p <- smf_publication_plot(fit, type = "observed_predicted")
smf_reporting_checklist(fit)
}
\keyword{models}
