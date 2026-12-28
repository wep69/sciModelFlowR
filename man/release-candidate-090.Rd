\name{release-candidate-090}
\alias{release-candidate-090}
\alias{smf_api_catalog}
\alias{smf_backend_matrix}
\alias{smf_deprecation_policy}
\alias{smf_release_candidate_audit}
\alias{smf_run_crosslang_validation}
\alias{smf_run_reference_validation}
\alias{smf_validate_crosslang_fixtures}
\title{Release-candidate validation and API evidence}
\usage{
smf_api_catalog()
smf_backend_matrix()
smf_deprecation_policy()
smf_release_candidate_audit(runtime_certified = FALSE)
smf_run_crosslang_validation(path = NULL)
smf_run_reference_validation(tolerance = list(prediction = 1e-10, metric = 1e-12))
smf_validate_crosslang_fixtures(path = NULL)
}
\arguments{
\item{runtime_certified}{Whether runtime certification evidence is claimed in the audit.}
\item{path}{File or directory path; NULL uses the packaged/default location where applicable.}
\item{tolerance}{Numeric tolerance, or named list of tolerances, for validation/diagnostic comparisons.}
}
\description{
Reads the frozen API/backend evidence and executes source-level Gold, reference, and neutral R/Python fixture checks without implying runtime certification.

Functions on this page:
\describe{
\item{\code{smf_api_catalog()}}{Release-candidate API catalog.}
\item{\code{smf_backend_matrix()}}{Optional-backend certification matrix.}
\item{\code{smf_deprecation_policy()}}{Return the 1.x deprecation policy contract.}
\item{\code{smf_release_candidate_audit()}}{Audit stable-release source evidence without claiming unexecuted runtime certification.}
\item{\code{smf_run_crosslang_validation()}}{Run cross-language fixture validation.}
\item{\code{smf_run_reference_validation()}}{Run independent deterministic reference validation.}
\item{\code{smf_validate_crosslang_fixtures()}}{Validate neutral R/Python fixtures structurally.}
}
}
\details{
These functions report source-level and fixture-level evidence only. Runtime, numerical, optional-backend, and CRAN-style certification are reported explicitly and are not inferred from source completeness; smf_release_candidate_audit() claims runtime certification only when runtime_certified = TRUE is declared with supporting evidence.

This is a grouped reference page: Usage shows the exact signature of every function listed, and Arguments is the union of their parameters. Where a parameter name is reused, its description covers the common meaning and the function title above states its role in that function. Defaults are shown in Usage; choices shown as c(...) are matched against the first choice unless the function documents otherwise.
}
\value{Catalog/matrix functions return data frames; the deprecation policy returns a list; validation functions return data frames or lists of check results; the audit returns an S7 ReleaseCandidateAudit object.}
\seealso{\link{smf_core_api}, \link{sciModelFlowR-package}}
\examples{
head(smf_api_catalog())
head(smf_backend_matrix())
smf_deprecation_policy()
smf_run_reference_validation()
smf_validate_crosslang_fixtures()
}
\keyword{models}
