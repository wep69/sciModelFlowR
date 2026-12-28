#' Validate a scientific design declaration
#' @export
smf_validate_design <- function(data, design, resampling=NULL) {
  cols <- unique(c(design@id_column, design@group_columns, design@block_columns, design@repeated_unit, design@time_column, design@coordinate_columns, design@external_domain_column, design@experimental_unit))
  .smf_abort_missing_columns(data, cols, "DesignSpec")
  warnings <- list()
  if (length(design@repeated_unit)) {
    tab <- table(data[[design@repeated_unit]])
    if (all(tab==1L)) warnings[[length(warnings)+1L]] <- smf_warning_record("REPEATED_UNIT_SINGLETON", "The declared repeated unit appears only once per unit.", "warning", evidence=list(variable=design@repeated_unit), suggested_action="Verify whether repeated_unit is the correct identifier.")
    if (!is.null(resampling) && resampling@method %in% c("holdout","stratified_holdout")) warnings[[length(warnings)+1L]] <- smf_warning_record("PSEUDOREPLICATION_RISK_RANDOM_SPLIT", "A random row-level split was requested for data with a declared repeated unit.", "high", evidence=list(repeated_unit=design@repeated_unit, method=resampling@method), suggested_action="Use group-aware resampling when it becomes available, or supply an externally grouped split manifest.")
  }
  if (length(design@time_column) && !inherits(data[[design@time_column]], c("Date","POSIXt")) && !is.numeric(data[[design@time_column]])) warnings[[length(warnings)+1L]] <- smf_warning_record("TIME_COLUMN_NONORDERED", "The declared time column is not numeric or a date/time class.", "high", evidence=list(variable=design@time_column), suggested_action="Encode time on an ordered scale before temporal validation.")
  if (length(design@coordinate_columns)) {
    bad <- !vapply(data[design@coordinate_columns], is.numeric, logical(1))
    if (any(bad)) .smf_abort("COORDINATES_NONNUMERIC", "Spatial coordinate columns must be numeric.", evidence=list(columns=design@coordinate_columns[bad]))
  }
  if (length(design@hierarchy)) {
    edges <- do.call(rbind, lapply(design@hierarchy, function(x) as.character(x)[1:2]))
    if (!is.null(edges) && nrow(edges)) {
      if (any(edges[,1]==edges[,2])) .smf_abort("HIERARCHY_SELF_EDGE", "Hierarchy cannot contain a self relationship.")
    }
  }
  warnings
}

#' Summarize the declared scientific design
#' @export
smf_design_summary <- function(data, design) {
  warnings <- smf_validate_design(data, design)
  counts <- function(cols) lapply(cols, function(nm) length(unique(data[[nm]])))
  list(id_column=design@id_column, group_columns=setNames(counts(design@group_columns), design@group_columns), block_columns=setNames(counts(design@block_columns), design@block_columns), repeated_unit=design@repeated_unit, time_column=design@time_column, coordinate_columns=design@coordinate_columns, external_domain_column=design@external_domain_column, experimental_unit=design@experimental_unit, warnings=warnings)
}

#' Screen a design for obvious pseudoreplication risk
#' @export
smf_check_pseudoreplication <- function(data, design, treatment=character()) {
  if (!length(design@experimental_unit) && !length(design@repeated_unit) && !length(design@group_columns)) return(list(status="unknown", warnings=list(smf_warning_record("EXPERIMENTAL_UNIT_UNDECLARED", "No experimental/repeated/group unit was declared.", "high", suggested_action="Declare the unit that was independently randomized or sampled."))))
  unit <- if (length(design@experimental_unit)) design@experimental_unit else if (length(design@repeated_unit)) design@repeated_unit else design@group_columns[[1]]
  .smf_abort_missing_columns(data, c(unit,treatment), "pseudoreplication screen")
  list(status="screened", unit=unit, n_units=length(unique(data[[unit]])), treatment=treatment)
}

# --- Supplied split/resamples vs declared design (Fase 1, B3) -----------------
# Declaring a design constrains the geometry of every split actually fitted,
# not only splits this package generates. A supplied holdout/k-fold collection
# therefore cannot smuggle row-wise geometry past a grouped, repeated, blocked,
# temporal, spatial or external-domain declaration: each fitted split is
# checked on the data it will be fitted on. Identity defects (declared row IDs
# duplicated, missing, or not matching the split's stored IDs, which would
# mean the indices point at different rows than the split was built for) are
# never overridable. Geometry defects abort unless the entry point recorded
# an explicit override, in which case they are returned as high warnings.

.smf_partition_indices <- function(split) {
  parts <- list(train=split@train_index, validation=split@validation_index, test=split@test_index)
  parts[lengths(parts) > 0L]
}

.smf_unit_key <- function(data, cols, idx) {
  pieces <- lapply(data[cols], function(z) {
    v <- as.character(z[idx]); v[is.na(v)] <- "\r<NA>"; v
  })
  do.call(paste, c(pieces, sep="\r"))
}

# Geometry violations of one split as warning records (severity "blocking";
# the caller downgrades to "high" under an explicit override).
.smf_split_design_violations <- function(data, design, split) {
  parts <- .smf_partition_indices(split)
  violations <- list()
  add <- function(code, message, evidence) {
    violations[[length(violations)+1L]] <<- smf_warning_record(code, message, "blocking",
      evidence=c(list(split_id=split@id, split_method=split@method), evidence),
      suggested_action="Supply a split whose geometry respects the declared design, or record an explicit override at the entry point.",
      override_allowed=TRUE)
  }
  # Independent units must not straddle partitions. Group/block columns act
  # as the interaction the package's own group/blocked resamplers hold out.
  unit_sets <- list(
    list(cols=design@group_columns, code="SPLIT_GROUP_OVERLAP", label="group"),
    list(cols=design@block_columns, code="SPLIT_BLOCK_OVERLAP", label="block"),
    list(cols=design@repeated_unit, code="SPLIT_REPEATED_UNIT_OVERLAP", label="repeated unit"),
    list(cols=design@experimental_unit, code="SPLIT_EXPERIMENTAL_UNIT_OVERLAP", label="experimental unit")
  )
  for (unit in unit_sets) {
    if (!length(unit$cols)) next
    .smf_abort_missing_columns(data, unit$cols, "DesignSpec")
    keys <- lapply(parts, function(idx) unique(.smf_unit_key(data, unit$cols, idx)))
    for (i in seq_len(length(keys)-1L)) for (j in (i+1L):length(keys)) {
      overlap <- intersect(keys[[i]], keys[[j]])
      if (length(overlap)) add(unit$code,
        paste0("Declared ", unit$label, " unit(s) appear in both ", names(keys)[[i]], " and ",
               names(keys)[[j]], " partitions of a supplied split."),
        list(unit_columns=unit$cols, partitions=c(names(keys)[[i]], names(keys)[[j]]),
             n_overlap_units=length(overlap),
             overlap_units=head(gsub("\r", "|", overlap, fixed=TRUE), 10L)))
    }
  }
  # Temporal design: analysis must end before assessment begins.
  if (length(design@time_column)) {
    .smf_abort_missing_columns(data, design@time_column, "DesignSpec")
    t_all <- data[[design@time_column]]
    if (!(is.numeric(t_all) || inherits(t_all, c("Date", "POSIXt"))))
      add("SPLIT_TIME_UNORDERED", "Declared time column is not numeric or date/time, so temporal split geometry cannot be verified.",
          list(time_column=design@time_column))
    else {
      t_num <- as.numeric(t_all)
      if (anyNA(t_num[unlist(parts)]))
        add("SPLIT_TIME_MISSING", "Declared time column contains missing values inside a supplied split, so temporal geometry cannot be verified.",
            list(time_column=design@time_column))
      train_max <- max(t_num[parts$train])
      for (nm in setdiff(names(parts), "train")) {
        assess_min <- min(t_num[parts[[nm]]])
        if (is.finite(train_max) && is.finite(assess_min) && train_max >= assess_min)
          add("SPLIT_TIME_OVERLAP",
              paste0("Supplied split trains on observations at or after the start of its ", nm,
                     " partition under a declared temporal design."),
              list(time_column=design@time_column, partition=nm,
                   train_max=train_max, assessment_min=assess_min))
      }
    }
  }
  # Spatial design: identical locations must not straddle partitions, and a
  # split labelled row-wise (holdout/k-fold/Monte Carlo) is not spatial
  # validation geometry however it was supplied.
  if (length(design@coordinate_columns) == 2L) {
    .smf_abort_missing_columns(data, design@coordinate_columns, "DesignSpec")
    xy <- data[design@coordinate_columns]
    if (all(vapply(xy, is.numeric, logical(1)))) {
      loc <- paste(sprintf("%.17g", xy[[1]]), sprintf("%.17g", xy[[2]]), sep="\r")
      train_loc <- unique(loc[parts$train])
      for (nm in setdiff(names(parts), "train")) {
        overlap <- intersect(train_loc, unique(loc[parts[[nm]]]))
        overlap <- overlap[!grepl("NA", overlap, fixed=TRUE)]
        if (length(overlap)) add("SPLIT_SPATIAL_LOCATION_OVERLAP",
          paste0("Identical declared coordinates appear in both train and ", nm,
                 " partitions of a supplied split."),
          list(coordinate_columns=design@coordinate_columns, partition=nm,
               n_overlap_locations=length(overlap)))
      }
    }
    if (split@method %in% c("holdout", "stratified_holdout", "kfold", "repeated_kfold", "monte_carlo"))
      add("SPLIT_SPATIAL_ROW_SPLIT",
          "A row-wise split was supplied under a declared spatial design; spatial block/cluster/buffered/leave-location-out geometry is required.",
          list(coordinate_columns=design@coordinate_columns))
  }
  # An external-domain split must actually hold out distinct domain values.
  if (length(design@external_domain_column) && identical(split@method, "external")) {
    .smf_abort_missing_columns(data, design@external_domain_column, "DesignSpec")
    train_dom <- unique(.smf_unit_key(data, design@external_domain_column, parts$train))
    test_dom <- unique(.smf_unit_key(data, design@external_domain_column, parts$test))
    overlap <- intersect(train_dom, test_dom)
    if (length(overlap)) add("SPLIT_EXTERNAL_DOMAIN_OVERLAP",
      "External-domain split shares declared domain values between train and test partitions.",
      list(domain_column=design@external_domain_column, n_overlap_domains=length(overlap),
           overlap_domains=head(overlap, 10L)))
  }
  violations
}

# Identity integrity of one split against declared row IDs. Never overridable:
# if the stored IDs do not match the rows the indices select in this data,
# the split was built for different (or reordered) data.
.smf_assert_split_identity <- function(data, split, id_columns) {
  warnings <- list()
  for (id in id_columns) {
    findings <- .smf_id_integrity_findings(data, id)
    if (length(findings)) .smf_abort("BLOCKING_DATA_AUDIT",
      "Declared row-ID identity is broken, so supplied split membership cannot be trusted.",
      evidence=list(warnings=findings), class="smf_leakage_error")
    stored <- list(train=split@train_ids, validation=split@validation_ids, test=split@test_ids)
    parts <- .smf_partition_indices(split)
    for (nm in names(parts)) {
      expected <- data[[id]][parts[[nm]]]
      if (identical(as.character(stored[[nm]]), as.character(expected))) next
      # A split built without an ID column stores bare row indices: it makes
      # no identity claim, so membership is fitted as-is but cannot be
      # verified against reordered data. Stored IDs that claim an identity
      # different from the rows selected are a hard mismatch.
      if (identical(as.character(stored[[nm]]), as.character(parts[[nm]]))) {
        warnings[[length(warnings)+1L]] <- smf_warning_record("SPLIT_ID_UNVERIFIED",
          paste0("Split was built without ID column '", id,
                 "'; membership is taken from row indices and cannot be verified against reordered data."),
          "high", evidence=list(id_column=id, partition=nm, split_id=split@id),
          suggested_action=paste0("Rebuild the split with id_column='", id, "' or import its manifest by ID."),
          override_allowed=TRUE)
        next
      }
      .smf_abort("SPLIT_ID_MISMATCH",
        paste0("Supplied split ", nm, " IDs do not match ID column '", id,
               "' at the split indices in this data; rebuild the split on this data with id_column='", id,
               "' or import its manifest by ID."),
        evidence=list(id_column=id, partition=nm, split_id=split@id),
        class="smf_leakage_error")
    }
  }
  warnings
}

# Validate one split that is about to be fitted. Returns warning records
# (empty unless an explicit override downgraded geometry violations).
.smf_validate_split_design <- function(data, design, split, id_columns=character(), override=FALSE) {
  smf_validate_split(split, nrow(data))
  smf_validate_design(data, design)
  identity_warnings <- .smf_assert_split_identity(data, split, id_columns)
  violations <- .smf_split_design_violations(data, design, split)
  if (!length(violations)) return(.smf_aggregate_split_warnings(identity_warnings))
  if (!isTRUE(override)) .smf_abort("SPLIT_DESIGN_MISMATCH",
    paste0("Supplied split geometry violates the declared design: ",
           paste(unique(vapply(violations, function(w) w@code, character(1))), collapse=", "), "."),
    evidence=list(warnings=violations), class="smf_design_mismatch_error")
  .smf_aggregate_split_warnings(c(identity_warnings,
    lapply(violations, function(w) smf_warning_record(w@code, w@message, "high",
      evidence=w@evidence, suggested_action=w@suggested_action, override_allowed=TRUE))))
}

# Collapse per-split warning records to one per code (evidence keeps every
# affected split) so an overridden collection does not repeat itself per fold.
.smf_aggregate_split_warnings <- function(warnings) {
  if (!length(warnings)) return(list())
  codes <- vapply(warnings, function(w) w@code, character(1))
  lapply(unique(codes), function(code) {
    z <- warnings[codes == code]; first <- z[[1]]
    evidence <- first@evidence
    evidence$n_splits <- length(unique(vapply(z, function(w) w@evidence$split_id %||% "", character(1))))
    evidence$split_ids <- unique(vapply(z, function(w) w@evidence$split_id %||% "", character(1)))
    smf_warning_record(code, first@message, first@severity, evidence=evidence,
      suggested_action=first@suggested_action, override_allowed=first@override_allowed)
  })
}

# Validate every split of a supplied/generated collection before fitting any.
.smf_validate_resamples_design <- function(data, design, resamples, id_columns=character(), override=FALSE) {
  if (!length(resamples@splits)) .smf_abort("RESAMPLES_EMPTY",
    "ResampleCollection contains no splits to fit.", class="smf_resampling_error")
  smf_validate_design(data, design)
  violations <- list(); violating <- character(); identity_warnings <- list()
  for (split in resamples@splits) {
    smf_validate_split(split, nrow(data))
    identity_warnings <- c(identity_warnings, .smf_assert_split_identity(data, split, id_columns))
    v <- .smf_split_design_violations(data, design, split)
    if (length(v)) { violations <- c(violations, v); violating <- c(violating, split@id) }
  }
  if (!length(violations)) return(.smf_aggregate_split_warnings(identity_warnings))
  if (!isTRUE(override)) .smf_abort("SPLIT_DESIGN_MISMATCH",
    paste0("Supplied resamples geometry violates the declared design in ",
           length(violating), " of ", length(resamples@splits), " split(s): ",
           paste(unique(vapply(violations, function(w) w@code, character(1))), collapse=", "), "."),
    evidence=list(warnings=violations, violating_split_ids=violating,
                  n_splits=length(resamples@splits)),
    class="smf_design_mismatch_error")
  .smf_aggregate_split_warnings(c(identity_warnings,
    lapply(violations, function(w) smf_warning_record(w@code, w@message, "high",
      evidence=w@evidence, suggested_action=w@suggested_action, override_allowed=TRUE))))
}
