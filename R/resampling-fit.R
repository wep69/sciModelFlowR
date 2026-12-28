# Entry-point override recorded by smf_tune()/smf_nested_tune()/
# smf_benchmark()/smf_resample_experiment(). Those entry points do not thread
# `override` down to the per-split fit, so the choke point below reads it from
# the calling entry frame; an explicit override therefore still downgrades
# design-geometry defects to warnings, while leakage/identity defects abort
# regardless. Direct internal calls get no override.
.smf_entry_override <- function() {
  calls <- sys.calls(); frames <- sys.frames()
  for (i in rev(seq_along(calls))) {
    fn <- paste(deparse(calls[[i]][[1L]]), collapse="")
    if (grepl("(^|::)smf_(tune|nested_tune|benchmark|resample_experiment)$", fn) &&
        exists("override", envir=frames[[i]], inherits=FALSE))
      return(isTRUE(get("override", envir=frames[[i]], inherits=FALSE)))
  }
  FALSE
}

# Every managed resampling fit passes through here: smf_resample_experiment()
# directly, smf_benchmark() through it, and smf_tune()/smf_nested_tune()
# through their per-configuration split fits. Auditing leakage and split
# geometry here (Fase 1, B2/B3) therefore closes all three entry points,
# including supplied resamples that bypass smf_make_resampler().
.smf_fit_one_split <- function(spec, data, split, override=NULL, .entry_audited=FALSE) {
  warnings <- list()
  if (!isTRUE(.entry_audited)) {
    .smf_assert_no_blocking_leakage(data, spec@data, spec@design)
    warnings <- .smf_validate_split_design(data, spec@design, split,
      id_columns=.smf_declared_id_columns(spec@data, spec@design),
      override=if (is.null(override)) .smf_entry_override() else isTRUE(override))
  }
  train<-data[split@train_index,,drop=FALSE]; test<-data[split@test_index,,drop=FALSE]
  core<-.smf_fit_supervised_partition(spec,train,test,calibration_data=NULL,seed=split@seed+as.integer(sum(split@test_index)%%100000L))
  list(split=split,preprocessor=core$preprocessor,feature_result=core$feature_result,imbalance=core$imbalance,fit=core$adapter_fit,calibration=core$calibration,prediction=core$estimate,probabilities=core$probabilities,distribution=core$distribution,truth=core$truth,metrics=core$metrics,warnings=warnings)
}

#' Fit a supervised experiment independently across design-aware resamples
#' @export
smf_resample_experiment <- function(spec,data,resamples=NULL,override=FALSE) {
  smf_validate_schema(data,spec@data)
  audit_warnings<-.smf_assert_no_blocking_leakage(data,spec@data,spec@design)
  if(is.null(resamples)) resamples<-smf_make_resampler(data,spec@resampling,spec@design,spec@task,override=override)
  if(!S7::S7_inherits(resamples,ResampleCollection)) cli::cli_abort("{.arg resamples} must be a ResampleCollection.")
  primary_id<-.smf_primary_id_column(spec@data,spec@design)
  design_warnings<-.smf_validate_resamples_design(data,spec@design,resamples,
    id_columns=primary_id,override=override)
  if(length(primary_id)) {
    splits<-lapply(resamples@splits,function(sp) SplitRecord(id=sp@id,method=sp@method,
      train_index=sp@train_index,validation_index=sp@validation_index,test_index=sp@test_index,
      train_ids=data[[primary_id]][sp@train_index],
      validation_ids=data[[primary_id]][sp@validation_index],
      test_ids=data[[primary_id]][sp@test_index],
      seed=sp@seed,hash=sp@hash,summary=sp@summary))
    resamples<-ResampleCollection(method=resamples@method,splits=splits,seed=resamples@seed,
      source_spec=resamples@source_spec,design=resamples@design,
      manifest_hash=smf_hash(lapply(splits,smf_split_manifest)),
      diagnostics=resamples@diagnostics,nested=resamples@nested)
  }
  warnings<-c(audit_warnings,design_warnings)
  smf_require_capability(spec@model@engine,.smf_task_capability(spec@task))
  fold_results<-lapply(resamples@splits,function(s).smf_fit_one_split(spec,data,s,override=override,.entry_audited=TRUE))
  metric_rows<-do.call(rbind,lapply(seq_along(fold_results),function(i){z<-fold_results[[i]]$metrics;z$fold<-i;z$split_id<-fold_results[[i]]$split@id;z}))
  group_cols<-intersect(c("metric","target"),names(metric_rows)); key<-interaction(metric_rows[group_cols],drop=TRUE,lex.order=TRUE)
  agg<-do.call(rbind,lapply(split(metric_rows,key),function(z){base<-data.frame(metric=z$metric[[1]],mean=mean(z$value,na.rm=TRUE),sd=stats::sd(z$value,na.rm=TRUE),min=min(z$value,na.rm=TRUE),max=max(z$value,na.rm=TRUE),n_folds=nrow(z),row.names=NULL);if("target"%in%names(z))base$target<-z$target[[1]];base}))
  meta<-ResultMeta(run_id=.smf_new_run_id(),created_at=.smf_now(),package_version=.smf_version(),backend=spec@model@engine,backend_version=character(),data_hash=smf_data_hash(data),split_hash=resamples@manifest_hash,spec_hash=smf_hash(spec),seed=spec@resampling@seed,warnings=warnings,provenance=list(operation="resample_experiment",calibration_fold_safe=TRUE,imbalance_fold_safe=TRUE,leakage_audit=TRUE,design_geometry_checked=TRUE,design_override=isTRUE(override)))
  ResampleResult(meta=meta,spec=spec,resamples=resamples,fold_results=fold_results,metrics=metric_rows,aggregate=agg,warnings=warnings)
}
