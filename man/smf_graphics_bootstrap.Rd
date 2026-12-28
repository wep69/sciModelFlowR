\name{smf_graphics_bootstrap}
\alias{smf_graphics_bootstrap}
\alias{autoplot}
\alias{theme_smf}
\alias{theme_smf_pub}
\alias{smf_palette}
\alias{scale_colour_smf}
\alias{scale_color_smf}
\alias{scale_fill_smf}
\alias{smf_bootstrap_diagnostics}
\alias{smf_bootstrap_632}
\alias{smf_selection_stability}
\alias{smf_bootstrap_coverage}
\title{Publication graphics and bootstrap diagnostics}
\usage{
autoplot(object, ...)
theme_smf(base_size = 11, base_family = "", ink = "#1B2A41", paper = "white",
  accent = "#0072B2", grid = TRUE)
theme_smf_pub(...)
smf_palette(n = NULL)
scale_colour_smf(discrete = TRUE, ...)
scale_color_smf(...)
scale_fill_smf(discrete = TRUE, ...)
smf_bootstrap_diagnostics(result)
smf_bootstrap_632(apparent_error, oob_error, no_information_error = NULL,
  method = c("632plus", "632"))
smf_selection_stability(selection)
smf_bootstrap_coverage(simulate, statistic, truth, spec, n_sim = 200L, seed = 260915L,
  design = smf_design_spec(), override = FALSE)
}
\arguments{
\item{object}{Result, fit, or adapter object the function operates on.}
\item{...}{Additional arguments passed to methods or to the underlying backend/adapter, as applicable to the function.}
\item{base_size}{Base font size in points.}
\item{base_family}{Base font family.}
\item{ink}{Text/axis colour.}
\item{paper}{Panel/background colour.}
\item{accent}{Accent colour for titles and rules.}
\item{grid}{Threshold grid searched, or whether major grid lines are drawn, depending on the function.}
\item{n}{Count whose meaning depends on the function (palette size, rows, configurations, or draws); see Usage defaults.}
\item{discrete}{Discrete or continuous colour/fill scale.}
\item{result}{sciModelFlowR result object returned by a fitting, resampling, bootstrap, or explanation function.}
\item{apparent_error}{Training/apparent error estimate.}
\item{oob_error}{Out-of-bag bootstrap error estimate.}
\item{no_information_error}{No-information error, required for the .632+ estimator.}
\item{method}{Method name; one of the choices shown in Usage where choices are shown.}
\item{selection}{Binary resample-by-feature selection matrix.}
\item{simulate}{Function of simulation index returning a data frame with known truth.}
\item{statistic}{Statistic function applied to each resample, or statistic name in a bootstrap specification.}
\item{truth}{Observed outcome values aligned with predictions/probabilities.}
\item{spec}{Specification object created by the corresponding smf_*_spec() constructor; see the function list.}
\item{n_sim}{Number of simulations attempted.}
\item{seed}{Random seed for reproducibility.}
\item{design}{Scientific design specification created by smf_design_spec(); NULL uses defaults or no declared design, depending on the function.}
\item{override}{Explicitly override a design/resampling safeguard; recorded when used.}
}
\description{
autoplot() returns a composable ggplot for the main result classes and plot() draws it. Intervals are drawn only when stored in the result; otherwise the caption declares point values only. Alt text is attached as smf_alt_text. Bootstrap diagnostics count failures in the attempted denominator and report Monte Carlo error for the bootstrap mean. BCa instability falls back to a declared percentile interval, never silently. Predictive performance does not establish causal effects.

Functions on this page:
\describe{
\item{\code{autoplot()}}{Plot a sciModelFlowR result with ggplot2 (re-exported generic).}
\item{\code{theme_smf()}}{Publication theme for sciModelFlowR graphics.}
\item{\code{theme_smf_pub()}}{Publication theme for sciModelFlowR graphics (alias of theme_smf).}
\item{\code{smf_palette()}}{Colour-blind-safe sciModelFlowR palette.}
\item{\code{scale_colour_smf()}}{sciModelFlowR colour scales.}
\item{\code{scale_color_smf()}}{sciModelFlowR colour scales (US spelling alias of scale_colour_smf).}
\item{\code{scale_fill_smf()}}{sciModelFlowR fill scales.}
\item{\code{smf_bootstrap_diagnostics()}}{Bootstrap diagnostics with Monte Carlo error and failure accounting.}
\item{\code{smf_bootstrap_632()}}{.632 and .632+ bootstrap error estimators (opt-in).}
\item{\code{smf_selection_stability()}}{Nogueira stability index for feature selection.}
\item{\code{smf_bootstrap_coverage()}}{Known-truth bootstrap coverage simulation.}
}
}
\details{
autoplot is the ggplot2 generic re-exported by sciModelFlowR, with methods registered for the main result classes; call it as ggplot2::autoplot(result) (or attach ggplot2) so the generic is found. Themes, palette, and scales are composable ggplot2 components.

This is a grouped reference page: Usage shows the exact signature of every function listed, and Arguments is the union of their parameters. Where a parameter name is reused, its description covers the common meaning and the function title above states its role in that function. Defaults are shown in Usage; choices shown as c(...) are matched against the first choice unless the function documents otherwise.
}
\value{A ggplot object, theme, scale, palette, or diagnostic tibble.}
\seealso{\link{additional-api-070}, \link{reporting-090}, \link{smf_table}}
\examples{
smf_palette(3)
theme_smf()
smf_bootstrap_632(0.10, 0.20, 0.50)
smf_selection_stability(matrix(c(1, 0, 1, 1, 1, 0, 1, 0, 0),
                               nrow = 3, byrow = TRUE))
set.seed(1)
dat <- data.frame(y = rnorm(40))
boot <- smf_bootstrap(dat, smf_bootstrap_spec(n_resamples = 49L),
                      function(d) c(mean_y = mean(d$y)))
smf_bootstrap_diagnostics(boot)
p <- ggplot2::autoplot(boot)
}
\keyword{models}
