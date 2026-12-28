\name{smf_table}
\alias{smf_table}
\alias{smf_interpret_table}
\alias{tidy}
\alias{glance}
\title{Interpretation tables for sciModelFlowR results}
\usage{
smf_table(x, component = NULL, digits = 3L, format = c("tinytable", "html", "latex",
  "typst", "markdown", "tibble"), caption = NULL, ...)
smf_interpret_table(x, component = NULL, ...)
tidy(x, ...)
glance(x, ...)
}
\arguments{
\item{x}{Input object, predictor matrix/data frame, or result object, depending on the function; see the function list.}
\item{component}{Result component to tabulate or plot; NULL or one of the choices shown in Usage, depending on the function.}
\item{digits}{Rounding digits for numeric columns.}
\item{format}{Output format; one of the choices shown in Usage.}
\item{caption}{Optional table caption.}
\item{...}{Additional arguments passed to methods or to the underlying backend/adapter, as applicable to the function.}
}
\description{
tidy() returns one row per estimable unit and glance() one row for the main result classes. Uncertainty is labelled when interval columns exist and its absence is declared otherwise. Predictive performance does not establish causal effects.

Functions on this page:
\describe{
\item{\code{smf_table()}}{Render a sciModelFlowR result as a formatted table.}
\item{\code{smf_interpret_table()}}{Interpretation table for a sciModelFlowR result.}
\item{\code{tidy()}}{Tidy a sciModelFlowR result into one row per estimable unit.}
\item{\code{glance()}}{Glance at a sciModelFlowR result in one row.}
}
}
\details{
smf_interpret_table() is the package-native interpretation table behind tidy()/glance(); smf_table() renders it (or a data frame) through tinytable or as a tibble/text format. Interval semantics are carried in the smf_uncertainty attribute when present.

This is a grouped reference page: Usage shows the exact signature of every function listed, and Arguments is the union of their parameters. Where a parameter name is reused, its description covers the common meaning and the function title above states its role in that function. Defaults are shown in Usage; choices shown as c(...) are matched against the first choice unless the function documents otherwise.
}
\value{A tibble, a tinytable object, or rendered text.}
\seealso{\link{reporting-090}, \link{smf_graphics_bootstrap}, \link{smf_core_api}}
\examples{
smf_table(data.frame(metric = "rmse", estimate = 1.234),
          format = "tibble")
set.seed(1)
dat <- data.frame(id = 1:60, x = rnorm(60)); dat$y <- 1 + 2 * dat$x + rnorm(60)
spec <- smf_experiment_spec(
  task = smf_task_spec("regression", "y"),
  data = smf_data_spec("y", predictors = "x", id_column = "id"),
  model = smf_model_spec("linear_regression"))
fit <- smf_fit_experiment(spec, dat)
tidy(fit)
glance(fit)
}
\keyword{models}
