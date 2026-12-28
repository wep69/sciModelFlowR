#' Protected external-domain validation without refitting
#'
#' Applies the already fitted preprocessing, feature, model and calibration state to a
#' genuinely external dataset. No model component is updated from external labels.
#' @export
smf_external_validate <- function(result, external_data, domain_name="external", metrics=NULL,
                                  truth=NULL, id_column=NULL) {
  if (!S7::S7_inherits(result, ExperimentResult))
    cli::cli_abort("{.arg result} must be an ExperimentResult.")
  domain_name <- .smf_scalar_chr(domain_name, "domain_name")
  if (!is.data.frame(external_data) || !nrow(external_data))
    cli::cli_abort("{.arg external_data} must be a non-empty data frame.")
  target <- result@spec@task@target
  # Protected external validation (Fase 1, B4): external rows must not be
  # development rows. Compare external IDs against every development
  # partition (train/validation/test) before predicting. The ID column is
  # the one declared in the design/data spec, or `id_column` when nothing
  # was declared; a conflicting `id_column` cannot be compared against the
  # development IDs and is rejected rather than silently relabelled.
  declared_id <- .smf_primary_id_column(result@spec@data, result@spec@design)
  if (!is.null(id_column)) {
    id_column <- .smf_scalar_chr(id_column, "id_column")
    if (length(declared_id) && !identical(id_column, declared_id))
      .smf_abort("EXTERNAL_ID_COLUMN_MISMATCH",
        paste0("id_column='", id_column, "' does not match the declared development ID column '",
               declared_id, "'; external overlap cannot be checked across different ID columns."),
        evidence=list(id_column=id_column, declared_id_column=declared_id),
        class="smf_leakage_error")
  }
  effective_id <- if (length(declared_id)) declared_id else id_column
  overlap_warnings <- list(); overlap_check <- "unverifiable_no_id"
  if (!is.null(effective_id) && length(effective_id)) {
    if (!effective_id %in% names(external_data))
      .smf_abort("EXTERNAL_ID_MISSING",
        paste0("External data do not contain declared ID column '", effective_id,
               "', so overlap with development rows cannot be verified; protected external validation requires it."),
        evidence=list(id_column=effective_id), class="smf_leakage_error")
    external_ids <- external_data[[effective_id]]
    if (anyNA(external_ids))
      .smf_abort("EXTERNAL_ID_MISSING",
        paste0("External ID column '", effective_id, "' contains missing values; overlap cannot be verified."),
        evidence=list(id_column=effective_id, rows=which(is.na(external_ids))),
        class="smf_leakage_error")
    if (anyDuplicated(external_ids))
      .smf_abort("EXTERNAL_ID_DUPLICATED",
        paste0("External ID column '", effective_id, "' contains duplicate IDs."),
        evidence=list(id_column=effective_id, rows=which(duplicated(external_ids))),
        class="smf_leakage_error")
    split <- result@split
    dev_ids <- list(train=split@train_ids, validation=split@validation_ids, test=split@test_ids)
    # Legacy fits may store bare row indices for train/validation; those do
    # not identify development rows in ID space. Test identity is still
    # available from the prediction row IDs. Anything unverifiable is
    # reported, never silently treated as disjoint.
    normalized <- length(result@fit@training_summary$id_column) &&
      identical(result@fit@training_summary$id_column, effective_id)
    index_only <- function(ids, idx) !normalized &&
      identical(as.character(ids), as.character(idx))
    unverifiable <- character()
    if (index_only(dev_ids$train, split@train_index)) { unverifiable <- c(unverifiable, "train"); dev_ids$train <- NULL }
    if (length(dev_ids$validation) && index_only(dev_ids$validation, split@validation_index)) {
      unverifiable <- c(unverifiable, "validation"); dev_ids$validation <- NULL }
    if (index_only(dev_ids$test, split@test_index)) {
      if (!identical(as.character(result@prediction@row_ids), as.character(split@test_index)))
        dev_ids$test <- result@prediction@row_ids
      else { unverifiable <- c(unverifiable, "test"); dev_ids$test <- NULL }
    }
    overlap <- lapply(dev_ids, function(ids) intersect(as.character(external_ids), as.character(ids)))
    overlap <- overlap[lengths(overlap) > 0L]
    if (length(overlap))
      .smf_abort("EXTERNAL_ID_OVERLAP",
        paste0("External data overlap development rows in partition(s): ",
               paste(names(overlap), collapse=", "),
               ". Protected external validation requires genuinely external rows."),
        evidence=list(id_column=effective_id,
                      n_overlap=vapply(overlap, length, integer(1)),
                      overlap_ids=lapply(overlap, head, 20L)),
        class="smf_leakage_error")
    overlap_check <- if (length(unverifiable)) "partial_legacy_split_ids" else "id_disjoint"
    if (length(unverifiable)) overlap_warnings[[length(overlap_warnings)+1L]] <- smf_warning_record(
      "EXTERNAL_OVERLAP_PARTIALLY_UNVERIFIABLE",
      paste0("Development ", paste(unverifiable, collapse="/"),
             " IDs were stored as bare row indices in this result, so overlap against those partitions could not be verified."),
      severity="high", evidence=list(id_column=effective_id, partitions=unverifiable),
      suggested_action="Refit with the current package so development IDs are stored against the declared ID column.",
      override_allowed=FALSE)
  } else {
    overlap_warnings[[length(overlap_warnings)+1L]] <- smf_warning_record(
      "EXTERNAL_OVERLAP_UNVERIFIABLE",
      "No ID column was declared or supplied, so overlap between external and development rows cannot be verified; this is not protected external validation.",
      severity="high", evidence=list(),
      suggested_action="Declare id_column in the design/data spec (and include it in external data) so disjointness can be proven.",
      override_allowed=FALSE)
  }
  if (is.null(truth)) {
    if (all(target %in% names(external_data))) truth <- .smf_target_data(external_data, result@spec@task)
  }
  # smf_predict() replays the frozen preprocessing, feature state and probability calibrator.
  pred <- smf_predict(result, external_data)
  metric_tbl <- data.frame()
  if (!is.null(truth)) {
    metric_specs <- metrics %||% result@spec@metrics
    metric_tbl <- smf_evaluate(truth, pred, metric_specs,
      positive_label=if(length(result@spec@task@positive_label)) as.character(result@spec@task@positive_label) else NULL,
      threshold=if(is.null(result@spec@imbalance)) 0.5 else result@spec@imbalance@threshold)
  }
  diag <- .smf_external_domain_diagnostics(result, external_data)
  warnings <- overlap_warnings
  if (isTRUE(diag$unseen_levels > 0L)) warnings[[length(warnings)+1L]] <- smf_warning_record(
    "EXTERNAL_UNSEEN_LEVELS", "External data contain categorical levels absent from model-development preprocessing.",
    severity="high", evidence=diag, suggested_action="Inspect domain shift and avoid unsupported interpretation.", override_allowed=FALSE)
  if (isTRUE(diag$numeric_extreme_fraction > 0.10)) warnings[[length(warnings)+1L]] <- smf_warning_record(
    "EXTERNAL_NUMERIC_SHIFT", "More than 10% of external numeric cells are beyond four training-scale standard deviations.",
    severity="warning", evidence=diag, suggested_action="Report predictor-support shift with external performance.")
  ids <- if (!is.null(effective_id) && length(effective_id) && effective_id %in% names(external_data)) external_data[[effective_id]] else seq_len(nrow(external_data))
  pred_obj <- list(row_ids=ids, estimate=pred)
  ExternalValidationResult(domain_name=domain_name, metrics=metric_tbl, predictions=pred_obj,
    truth=truth, diagnostics=diag, warnings=warnings,
    provenance=list(source_run_id=result@manifest@run_id, source_spec_hash=result@manifest@spec_hash,
      source_preprocessing_hash=result@manifest@preprocessing_hash, refit=FALSE, recalibration=FALSE,
      external_data_hash=smf_data_hash(external_data), evaluated_at=.smf_now(),
      overlap_check=overlap_check, id_column=if (is.null(effective_id)) character() else effective_id))
}

.smf_external_domain_diagnostics <- function(result, data) {
  st <- result@fit@preprocessing@state
  unseen <- 0L; unseen_by_feature <- list()
  for (nm in st$categorical) if (nm %in% names(data)) {
    vals <- unique(as.character(data[[nm]][!is.na(data[[nm]])]))
    bad <- setdiff(vals, st$levels[[nm]])
    unseen_by_feature[[nm]] <- bad; unseen <- unseen + length(bad)
  }
  n_extreme <- 0L; n_numeric <- 0L
  for (nm in st$numeric) if (nm %in% names(data)) {
    z <- as.numeric(data[[nm]]); center <- st$centers[[nm]]; scale <- st$scales[[nm]]
    # When centering/scaling were disabled, use an empirical guard only if meaningful state exists.
    if (is.finite(scale) && scale > 0 && (abs(center) > 0 || abs(scale-1) > .Machine$double.eps^0.5)) {
      n_extreme <- n_extreme + sum(abs((z-center)/scale) > 4, na.rm=TRUE)
      n_numeric <- n_numeric + sum(is.finite(z))
    }
  }
  list(n=nrow(data), unseen_levels=unseen, unseen_by_feature=unseen_by_feature,
    numeric_extreme_fraction=if(n_numeric) n_extreme/n_numeric else 0,
    external_hash=smf_data_hash(data))
}

#' Compare internal and external validation domains
#' @export
smf_compare_validation_domains <- function(internal_result, external_result) {
  if (!S7::S7_inherits(internal_result, ExperimentResult)) cli::cli_abort("{.arg internal_result} must be an ExperimentResult.")
  if (!S7::S7_inherits(external_result, ExternalValidationResult)) cli::cli_abort("{.arg external_result} must be an ExternalValidationResult.")
  a <- internal_result@metrics; b <- external_result@metrics
  if (!is.data.frame(a) || !is.data.frame(b) || !nrow(a) || !nrow(b)) return(list(internal=a, external=b, comparison=data.frame()))
  common <- intersect(as.character(a$metric), as.character(b$metric))
  rows <- lapply(common, function(m) {
    ai <- a[a$metric==m,,drop=FALSE][1,]; bi <- b[b$metric==m,,drop=FALSE][1,]
    data.frame(metric=m, internal=ai$value, external=bi$value, delta=bi$value-ai$value,
      direction=ai$direction %||% NA_character_, row.names=NULL)
  })
  list(internal=a, external=b, comparison=if(length(rows)) do.call(rbind,rows) else data.frame(),
    external_diagnostics=external_result@diagnostics, warnings=external_result@warnings)
}
