\name{smf_tuning_api}
\alias{smf_tuning_api}
\alias{smf_param_dbl}
\alias{smf_param_int}
\alias{smf_param_fct}
\alias{smf_param_lgl}
\alias{smf_search_space}
\alias{smf_search_grid}
\alias{smf_search_random}
\alias{smf_tuning_spec}
\alias{smf_tune_objective}
\alias{smf_tune}
\alias{smf_nested_tune}
\alias{smf_pareto_front}
\alias{smf_select_compromise}
\alias{smf_benchmark_spec}
\alias{smf_benchmark}
\alias{smf_decide_benchmark}
\title{Scientific Hyperparameter Tuning and Benchmarking}
\usage{
smf_param_dbl(lower = NULL, upper = NULL, values = NULL, log = FALSE,
  depends_on = NULL, resource = FALSE)
smf_param_int(lower = NULL, upper = NULL, values = NULL, log = FALSE,
  depends_on = NULL, resource = FALSE)
smf_param_fct(values, depends_on = NULL)
smf_param_lgl(values = c(FALSE, TRUE), depends_on = NULL)
smf_search_space(..., parameters = NULL, metadata = list())
smf_search_grid(search_space, levels = 5L, max_size = 10000L)
smf_search_random(search_space, n = 20L, seed = 260915L)
smf_tuning_spec(method = c("grid", "random", "racing", "bayesian",
  "successive_halving", "hyperband"), budget = 20L, inner_resampling = NULL,
  objectives = list(), backend = c("native", "mlr3"), seed = 260915L,
  decision_rule = NULL, parameters = list())
smf_tune_objective(search_space, tuning, evaluator)
smf_tune(spec, data, search_space, tuning = smf_tuning_spec(), resamples = NULL,
  override = FALSE)
smf_nested_tune(spec, data, search_space, tuning, outer, inner, override = FALSE)
smf_pareto_front(data, objectives, directions)
smf_select_compromise(data, objectives, directions, rule)
smf_benchmark_spec(candidates, metrics = list(), resampling = NULL,
  decision_rule = NULL, compute_measures = c("fit_time", "predict_time", "total_time"),
  repetitions = 1L, seed = 260915L, parameters = list())
smf_benchmark(spec, data, benchmark, resamples = NULL, override = FALSE)
smf_decide_benchmark(result, decision_rule)
}
\arguments{
\item{lower}{Lower bound of a tuning parameter, or lower interval bound vector, depending on the function.}
\item{upper}{Upper bound of a tuning parameter, or upper interval bound vector, depending on the function.}
\item{values}{Candidate values for a categorical/logical tuning parameter, or explicit value set.}
\item{log}{Whether the tuning parameter is searched on a log scale.}
\item{depends_on}{Optional condition declaring when a tuning parameter is active.}
\item{resource}{Whether the tuning parameter is a resource (fidelity) parameter.}
\item{...}{Additional arguments passed to methods or to the underlying backend/adapter, as applicable to the function.}
\item{parameters}{Named list of additional method/backend parameters.}
\item{metadata}{Named list of metadata attached to the object.}
\item{search_space}{Search space created by smf_search_space().}
\item{levels}{Number of grid levels per tuning parameter.}
\item{max_size}{Maximum number of grid configurations generated.}
\item{n}{Count whose meaning depends on the function (palette size, rows, configurations, or draws); see Usage defaults.}
\item{seed}{Random seed for reproducibility.}
\item{method}{Method name; one of the choices shown in Usage where choices are shown.}
\item{budget}{Maximum number of candidate configurations evaluated during tuning.}
\item{inner_resampling}{Inner resampling specification used during tuning; NULL uses the default.}
\item{objectives}{Objective names, or list of objective metric specifications, depending on the function.}
\item{backend}{Backend name; one of the choices shown in Usage. Optional backends require their package to be installed.}
\item{decision_rule}{Explicit decision/compromise rule (list) or NULL when no automatic selection is declared.}
\item{tuning}{Tuning specification created by smf_tuning_spec(), or NULL when absent.}
\item{evaluator}{Callback evaluating one candidate configuration and returning named metric values.}
\item{spec}{Specification object created by the corresponding smf_*_spec() constructor; see the function list.}
\item{data}{Data frame (or data specification component) the function operates on; see the function list for its role in each function.}
\item{resamples}{Resampling collection, or NULL to build resamples from the specification.}
\item{override}{Explicitly override a design/resampling safeguard; recorded when used.}
\item{outer}{Outer resampling specification or outer resamples for nested designs.}
\item{inner}{Inner resampling specification or inner resamples for nested designs.}
\item{directions}{Named character vector of objective directions (minimize/maximize), named by objective.}
\item{rule}{Compromise rule list, for example list(type = "weighted_sum") or list(type = "lexicographic", order = ...).}
\item{candidates}{Named list of candidate model specifications (at least two for benchmarking).}
\item{metrics}{List of metric specifications, or metric names to compute.}
\item{resampling}{Resampling specification created by smf_resampling_spec(), or NULL when absent.}
\item{compute_measures}{Timing measures recorded during benchmarking.}
\item{repetitions}{Number of benchmark repetitions.}
\item{benchmark}{Benchmark specification created by smf_benchmark_spec(), or NULL when absent.}
\item{result}{sciModelFlowR result object returned by a fitting, resampling, bootstrap, or explanation function.}
}
\description{
Construct portable search spaces, execute design-aware hyperparameter optimization, separate inner model selection from outer generalization, analyze Pareto fronts, and benchmark candidate models on shared resamples.

Functions on this page:
\describe{
\item{\code{smf_param_dbl()}}{Define a continuous tuning parameter.}
\item{\code{smf_param_int()}}{Define an integer tuning parameter.}
\item{\code{smf_param_fct()}}{Define a categorical tuning parameter.}
\item{\code{smf_param_lgl()}}{Define a logical tuning parameter.}
\item{\code{smf_search_space()}}{Create a conditional hyperparameter search space.}
\item{\code{smf_search_grid()}}{Generate a deterministic grid from a SearchSpace.}
\item{\code{smf_search_random()}}{Draw random configurations from a SearchSpace.}
\item{\code{smf_tuning_spec()}}{Create a tuning specification.}
\item{\code{smf_tune_objective()}}{Tune an arbitrary objective callback using package-native search algorithms.}
\item{\code{smf_tune()}}{Tune model hyperparameters using design-aware inner resampling.}
\item{\code{smf_nested_tune()}}{Perform nested model selection with separate selection and generalization estimates.}
\item{\code{smf_pareto_front()}}{Return the nondominated Pareto set for explicit objectives.}
\item{\code{smf_select_compromise()}}{Select an explicit compromise from candidates or a Pareto set.}
\item{\code{smf_benchmark_spec()}}{Create a scientific benchmark specification.}
\item{\code{smf_benchmark()}}{Benchmark multiple candidate models on identical design-aware resamples.}
\item{\code{smf_decide_benchmark()}}{Recompute an explicit scientific benchmark decision rule.}
}
}
\details{
The tuning API blocks final-test roles from optimization. Multi-objective workflows return a Pareto set unless an explicit compromise rule is declared (see smf_select_compromise()). Benchmarking does not define a universal winner by default. The package-native tuning engine is the reference implementation; the mlr3 backend is optional and requires its packages.

This is a grouped reference page: Usage shows the exact signature of every function listed, and Arguments is the union of their parameters. Where a parameter name is reused, its description covers the common meaning and the function title above states its role in that function. Defaults are shown in Usage; choices shown as c(...) are matched against the first choice unless the function documents otherwise.
}
\value{Constructors return S7 specification objects. Tuning and benchmark functions return package-native result objects containing archives, split provenance, scientific warnings, and reproducibility metadata. Pareto/compromise helpers return data frames of candidate rows.}
\seealso{\link{additional-api-070}, \link{smf_core_api}}
\examples{
space <- smf_search_space(alpha = smf_param_dbl(0, 1),
                          k = smf_param_int(1L, 5L))
smf_search_grid(space, levels = 3L)
smf_search_random(space, n = 4L, seed = 42L)
cand <- data.frame(a = c(1, 2, 3), b = c(3, 2, 1))
smf_pareto_front(cand, c("a", "b"), c(a = "minimize", b = "minimize"))
smf_select_compromise(cand, c("a", "b"),
                      c(a = "minimize", b = "minimize"),
                      rule = list(type = "weighted_sum"))
smf_tune_objective(
  smf_search_space(alpha = smf_param_dbl(0, 1)),
  smf_tuning_spec("grid", budget = 5L,
                  objectives = list(smf_metric_spec("loss"))),
  function(cfg) c(loss = (cfg$alpha - 0.3)^2))
}
\keyword{models}
