#' Validate data against a DataSpec
#' @export
smf_validate_schema <- function(data, spec) {
  if (!is.data.frame(data)) cli::cli_abort("{.arg data} must be a data.frame-like object.")
  cols <- unique(c(spec@target, spec@predictors, spec@id_column, spec@categorical, spec@numeric))
  .smf_abort_missing_columns(data, cols, "DataSpec")
  invisible(TRUE)
}

#' Summarize missingness
#' @export
smf_missingness_report <- function(data) {
  data.frame(variable=names(data), n_missing=vapply(data, function(x) sum(is.na(x)), integer(1)), fraction_missing=vapply(data, function(x) mean(is.na(x)), numeric(1)), row.names=NULL)
}

# --- Leakage screening (Fase 1, B1) -------------------------------------------
# A predictor that is a deterministic or near-deterministic function of the
# target is target leakage, not a strong predictor: an exact copy, an affine
# recoding (x = a*y + b, a != 0), a monotone recoding, a relabelled copy
# (0/1 for no/yes, synonyms, swapped labels), a binned/rounded copy, or a
# copy plus noise small enough that |cor| > 0.999. All of these are
# "blocking" and cannot be overridden at a managed entry point; the
# 0.999 near-exact threshold is the one this package already used to flag
# LEAKAGE_NEAR_EXACT_NUMERIC, now enforced instead of merely reported.
# Correlation alone below that threshold is not treated as leakage.

.smf_leakage_record <- function(code, feature, target, evidence=list()) {
  smf_warning_record(code,
    paste0("Predictor '", feature, "' is a deterministic or near-deterministic copy of target '", target, "'."),
    "blocking",
    evidence=c(list(feature=feature, target=target), evidence),
    suggested_action="Remove post-outcome/target-derived variables or correct the schema.",
    override_allowed=FALSE)
}

# Numeric view of a column, or NULL when it is not numeric-like. Character /
# factor columns whose non-missing values all parse as numbers count, so a
# target copy stored as text ("2.5") is still screened numerically.
.smf_leakage_numeric <- function(z) {
  if (is.numeric(z) || is.logical(z)) return(as.numeric(z))
  if (is.factor(z) || is.character(z)) {
    txt <- as.character(z)
    num <- suppressWarnings(as.numeric(txt))
    if (all(is.na(txt) | !is.na(num)) && any(!is.na(num))) return(num)
  }
  NULL
}

.smf_leakage_categorical <- function(z) is.factor(z) || is.character(z) || is.logical(z)

# Eta-squared of numeric `z` grouped by categorical `g` (complete cases):
# 1 when the category determines the numeric value (recoded/binned copy).
.smf_leakage_eta_squared <- function(z, g) {
  ok <- !is.na(z) & !is.na(g)
  z <- z[ok]; g <- as.character(g[ok])
  n <- length(z); levels_g <- unique(g)
  # Many-level groupings determine any numeric column trivially (singletons);
  # only screen groupings coarse enough for determinism to be informative.
  if (n < 9L || length(levels_g) < 2L || length(levels_g) > min(50L, floor(n/3))) return(NULL)
  total <- sum((z - mean(z))^2)
  if (!is.finite(total) || total <= 0) return(NULL)
  within <- sum(vapply(split(z, g), function(v) sum((v - mean(v))^2), numeric(1)))
  list(eta_squared=1 - within/total, n=n, n_levels=length(levels_g))
}

# Majority-class purity of predicting `to` from `from` (complete cases).
.smf_leakage_purity <- function(from, to) {
  ok <- !is.na(from) & !is.na(to)
  from <- as.character(from[ok]); to <- as.character(to[ok])
  n <- length(to)
  if (!n) return(NULL)
  tab <- table(from, to)
  list(accuracy=sum(apply(tab, 1L, max))/n,
       baseline=max(colSums(tab))/n,
       n=n, n_from=nrow(tab), n_to=ncol(tab))
}

# Screen one predictor/target pair; returns one blocking record or NULL.
.smf_leakage_pair <- function(x, y, feature, target) {
  same <- length(x) == length(y) &&
    all((is.na(x) & is.na(y)) | (!is.na(x) & !is.na(y) & as.character(x) == as.character(y)))
  if (same) return(.smf_leakage_record("LEAKAGE_EXACT_TARGET_COPY", feature, target))

  x_num <- .smf_leakage_numeric(x); y_num <- .smf_leakage_numeric(y)
  x_cat <- .smf_leakage_categorical(x); y_cat <- .smf_leakage_categorical(y)

  # Both numeric-like: affine copy, near-exact copy, monotone copy. This also
  # covers a binary numeric recoding (0/1, 1/2, 10/20) of a binary numeric
  # target, which the previous >2-unique-values guard exempted.
  if (!is.null(x_num) && !is.null(y_num) && !(x_cat && y_cat)) {
    ok <- is.finite(x_num) & is.finite(y_num)
    if (sum(ok) >= 5L && stats::sd(x_num[ok]) > 0 && stats::sd(y_num[ok]) > 0) {
      r <- suppressWarnings(stats::cor(x_num[ok], y_num[ok]))
      if (is.finite(r) && abs(r) > 0.999) {
        rel_resid <- sqrt(max(0, 1 - r^2))
        slope <- stats::cov(x_num[ok], y_num[ok]) / stats::var(y_num[ok])
        evidence <- list(correlation=r, relative_residual_sd=rel_resid,
                         slope=slope, intercept=mean(x_num[ok]) - slope*mean(y_num[ok]),
                         n_complete=sum(ok))
        code <- if (rel_resid < 1e-8) "LEAKAGE_AFFINE_TARGET_COPY" else "LEAKAGE_NEAR_EXACT_NUMERIC"
        return(.smf_leakage_record(code, feature, target, evidence))
      }
      # Only an exact rank copy (rho == 1, e.g. rank(y) or a strictly
      # monotone recoding with no ties broken) is blocking on rank evidence
      # alone: a merely near-perfect Spearman correlation also occurs for
      # legitimate strong signals whose Pearson correlation is below 0.999.
      if (sum(ok) >= 10L) {
        rho <- suppressWarnings(stats::cor(x_num[ok], y_num[ok], method="spearman"))
        if (is.finite(rho) && abs(rho) > 1 - 1e-12)
          return(.smf_leakage_record("LEAKAGE_MONOTONE_TARGET_COPY", feature, target,
                                     list(spearman=rho, correlation=r, n_complete=sum(ok))))
      }
    }
    # A numeric predictor against a categorical target (or the reverse) is
    # screened by group determinism below, not by correlation with codes.
    if (!(x_cat || y_cat)) return(NULL)
  }

  # One numeric, one categorical: the category must not determine the
  # numeric value (0/1 copy of a factor target, binned numeric target, ...).
  if ((!is.null(x_num) && y_cat) || (!is.null(y_num) && x_cat)) {
    eta <- if (!is.null(x_num) && y_cat) .smf_leakage_eta_squared(x_num, y)
           else .smf_leakage_eta_squared(y_num, x)
    if (!is.null(eta) && eta$eta_squared > 0.999^2) {
      code <- if (eta$eta_squared > 1 - 1e-12) "LEAKAGE_RECODED_TARGET_COPY" else "LEAKAGE_NEAR_EXACT_NUMERIC"
      return(.smf_leakage_record(code, feature, target, eta))
    }
    if (!(x_cat && y_cat)) return(NULL)
  }

  # Both categorical: a relabelled copy maps bijectively (exactly or up to a
  # few flipped labels). A finer pure subdivision of the target is also
  # target-derived. Guard against many-level trivial purity and against a
  # near-constant target whose majority class already predicts everything.
  if (x_cat && y_cat) {
    fwd <- .smf_leakage_purity(x, y); rev <- .smf_leakage_purity(y, x)
    if (!is.null(fwd) && fwd$n_from >= 2L && fwd$n_to >= 2L) {
      bijective <- fwd$accuracy == 1 && !is.null(rev) && rev$accuracy == 1
      near <- fwd$accuracy >= 0.999 && fwd$baseline < 0.999 &&
        fwd$n_from <= min(50L, floor(fwd$n/3))
      if (bijective || near)
        return(.smf_leakage_record("LEAKAGE_RECODED_TARGET_COPY", feature, target,
          list(purity=fwd$accuracy, reverse_purity=if (is.null(rev)) NA_real_ else rev$accuracy,
               baseline=fwd$baseline, n_complete=fwd$n,
               n_predictor_levels=fwd$n_from, n_target_levels=fwd$n_to)))
    }
  }
  NULL
}

#' Screen predictors for target leakage
#' @export
smf_detect_leakage <- function(data, spec, design=NULL) {
  smf_validate_schema(data, spec)
  predictors <- if (length(spec@predictors)) spec@predictors else setdiff(names(data), c(spec@target, spec@id_column))
  findings <- list()
  for (target in spec@target) for (nm in predictors) {
    rec <- .smf_leakage_pair(data[[nm]], data[[target]], nm, target)
    if (!is.null(rec)) findings[[length(findings)+1L]] <- rec
  }
  findings
}

# Declared row-ID columns from a DataSpec and/or DesignSpec.
.smf_declared_id_columns <- function(data_spec=NULL, design=NULL) {
  cols <- character()
  if (!is.null(data_spec)) cols <- c(cols, data_spec@id_column)
  if (!is.null(design)) cols <- c(cols, tryCatch(design@id_column, error=function(e) character()))
  unique(cols[nzchar(cols)])
}

# The column split identity is stored against: design declaration first,
# then the data declaration.
.smf_primary_id_column <- function(data_spec=NULL, design=NULL) {
  if (!is.null(design) && length(tryCatch(design@id_column, error=function(e) character())))
    return(design@id_column[[1]])
  if (!is.null(data_spec) && length(data_spec@id_column)) return(data_spec@id_column[[1]])
  character()
}

# Duplicate or missing declared row IDs break split identity (the same unit
# can sit on both sides of a split), so they are blocking, not a warning.
.smf_id_integrity_findings <- function(data, id_columns) {
  findings <- list()
  for (id in id_columns) {
    .smf_abort_missing_columns(data, id, "declared row IDs")
    ids <- data[[id]]
    if (anyNA(ids)) findings[[length(findings)+1L]] <- smf_warning_record(
      "MISSING_IDS", paste0("Declared ID column '", id, "' contains missing values."),
      "blocking", evidence=list(id_column=id, rows=which(is.na(ids))),
      suggested_action="Supply a complete stable row ID or declare the repeated unit in DesignSpec.",
      override_allowed=FALSE)
    dup <- which(duplicated(ids) & !is.na(ids))
    if (length(dup)) findings[[length(findings)+1L]] <- smf_warning_record(
      "DUPLICATE_IDS", paste0("Declared ID column '", id, "' contains duplicate IDs."),
      "blocking", evidence=list(id_column=id, rows=dup),
      suggested_action="Row IDs must be unique; declare repeated measurements as a repeated/group unit in DesignSpec instead.",
      override_allowed=FALSE)
  }
  findings
}

# Managed-entry guard shared by fit/resample/tune/benchmark paths: abort on
# any blocking leakage or ID-integrity finding, return the rest as warnings.
.smf_assert_no_blocking_leakage <- function(data, data_spec, design=NULL) {
  findings <- c(smf_detect_leakage(data, data_spec, design),
                .smf_id_integrity_findings(data, .smf_declared_id_columns(data_spec, design)))
  blocking <- vapply(findings, function(w) identical(w@severity, "blocking"), logical(1))
  if (any(blocking)) .smf_abort("BLOCKING_DATA_AUDIT",
    "Data audit identified a blocking scientific defect (target leakage or broken row-ID identity).",
    evidence=list(warnings=findings[blocking]), class="smf_leakage_error")
  findings
}

#' Audit data quality and leakage risk
#' @export
smf_audit_data <- function(data, spec, design=NULL) {
  smf_validate_schema(data, spec)
  missing <- smf_missingness_report(data)
  dup_rows <- which(duplicated(data))
  id_columns <- .smf_declared_id_columns(spec, design)
  dup_ids <- integer()
  if (length(id_columns)) dup_ids <- which(duplicated(data[[id_columns[[1]]]]))
  card <- data.frame(variable=names(data), n_unique=vapply(data, function(x) length(unique(x[!is.na(x)])), integer(1)), row.names=NULL)
  leakage <- smf_detect_leakage(data, spec, design)
  flags <- list()
  if (length(dup_rows)) flags[[length(flags)+1L]] <- smf_warning_record("DUPLICATE_ROWS", "Duplicate rows were detected.", "warning", evidence=list(rows=dup_rows), suggested_action="Verify whether duplicates represent repeated measurements or accidental duplication.")
  flags <- c(flags, .smf_id_integrity_findings(data, id_columns), leakage)
  meta <- ResultMeta(run_id=.smf_new_run_id(), created_at=.smf_now(), package_version=.smf_version(), backend="core", backend_version=character(), data_hash=smf_data_hash(data), split_hash=character(), spec_hash=smf_hash(spec), seed=integer(), warnings=flags, provenance=list(operation="data_audit"))
  DataAuditResult(meta=meta, schema=list(names=names(data), classes=vapply(data, function(x) paste(class(x), collapse="/"), character(1)), n=nrow(data), p=ncol(data)), missingness=missing, duplicates=list(rows=dup_rows, ids=dup_ids), cardinality=card, leakage=leakage, quality_flags=flags)
}
