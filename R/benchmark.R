# Scientific benchmarking with explicit decision rules (0.4.0).

#' Create a scientific benchmark specification
#' @export
smf_benchmark_spec <- function(candidates, metrics=list(), resampling=NULL, decision_rule=NULL,
                               compute_measures=c("fit_time","predict_time","total_time"), repetitions=1L,
                               seed=260915L, parameters=list()) {
  if (is.null(names(candidates)) || any(!nzchar(names(candidates)))) names(candidates) <- paste0("candidate_",seq_along(candidates))
  BenchmarkSpec(candidates=candidates,metrics=metrics,resampling=resampling,decision_rule=decision_rule,
    compute_measures=.smf_chr(compute_measures),repetitions=as.integer(repetitions),seed=as.integer(seed),parameters=parameters)
}

.smf_benchmark_metrics <- function(bspec,spec) {
  z<-bspec@metrics; if(!length(z)) z<-spec@metrics; if(!is.list(z))z<-list(z)
  if(!length(z)) .smf_abort("BENCHMARK_METRICS_MISSING","Scientific benchmarking requires explicit metrics.",class="smf_benchmark_error")
  z
}

.smf_replace_model <- function(spec,model,metrics=NULL) {
  ExperimentSpec(task=spec@task,data=spec@data,design=spec@design,preprocessing=spec@preprocessing,resampling=spec@resampling,
    model=model,metrics=metrics %||% spec@metrics,features=spec@features,bootstrap=spec@bootstrap,probabilistic=spec@probabilistic,
    calibration=spec@calibration,imbalance=spec@imbalance,tuning=spec@tuning,benchmark=spec@benchmark,explain=spec@explain,reporting=spec@reporting,
    bayesian=spec@bayesian,deep_learning=spec@deep_learning,uncertainty=spec@uncertainty,reproducibility=spec@reproducibility)
}

.smf_benchmark_warning <- function(code, message, evidence=list()) {
  rec <- smf_warning_record(code, message, severity="warning", evidence=evidence)
  .smf_signal_warning(rec)
  rec
}

# B8: repetitions must not inflate n or narrow the interval without new
# information. The summary therefore (i) collapses repetitions whose
# per-split values are identical to a single effective repetition, and
# (ii) when more than one effective repetition remains, bases the SE/CI on
# repetition means (the independent unit), not on pooled correlated folds.
# With a single effective repetition the fold-level interval is reported as
# descriptive only, because folds share training data.
.smf_benchmark_summary <- function(perf, metrics) {
  rows<-list();k<-0L
  for(cand in unique(perf$candidate)) for(m in unique(perf$metric)) {
    z<-perf[perf$candidate==cand & perf$metric==m & is.finite(perf$value),,drop=FALSE]
    if(!nrow(z))next;k<-k+1L
    reps<-if("repetition" %in% names(z)) z$repetition else rep(1L,nrow(z))
    rep_ids<-unique(reps)
    # Signature of each repetition: its per-split values in split order.
    sig<-vapply(rep_ids,function(r){
      zz<-z[reps==r,,drop=FALSE]
      key<-if("split_id" %in% names(zz)) zz$split_id else seq_len(nrow(zz))
      paste(sprintf("%.17g",zz$value[order(key)]),collapse=",")
    },character(1))
    effective_ids<-rep_ids[!duplicated(sig)]
    rep_means<-vapply(effective_ids,function(r)mean(z$value[reps==r]),numeric(1))
    n_folds<-max(vapply(rep_ids,function(r)sum(reps==r),integer(1)))
    if(length(rep_means)>1L) {
      unit<-rep_means; basis<-"repetition_means"
    } else {
      unit<-z$value[reps==effective_ids[[1]]]
      basis<-if(length(rep_ids)>1L) "fold_values_duplicate_repetitions_collapsed_descriptive" else "fold_values_descriptive_correlated"
    }
    n<-length(unit); meanz<-mean(unit); sdz<-if(n>1)stats::sd(unit) else NA_real_
    se<-if(n>1)sdz/sqrt(n)else NA_real_; crit<-if(n>1)stats::qt(.975,n-1)else NA_real_
    rows[[k]]<-data.frame(candidate=cand,metric=m,mean=meanz,sd=sdz,se=se,
      lower=meanz-crit*se,upper=meanz+crit*se,n=n,
      n_repetitions=length(effective_ids),n_repetitions_requested=length(rep_ids),
      n_folds=n_folds,ci_basis=basis,stringsAsFactors=FALSE)
  }
  do.call(rbind,rows)
}

.smf_benchmark_rank_stability <- function(perf, metrics, collapse_duplicate_repetitions=FALSE) {
  dirs<-.smf_objective_directions(metrics); rows<-list();k<-0L
  if (isTRUE(collapse_duplicate_repetitions) && "repetition" %in% names(perf))
    perf<-perf[!duplicated(perf[c("candidate","metric","split_id","value")]),,drop=FALSE]
  key_cols<-intersect(c("repetition","split_id","metric"),names(perf))
  keys<-unique(perf[key_cols])
  for(j in seq_len(nrow(keys))) {
    sid<-keys$split_id[[j]]; m<-keys$metric[[j]]
    z<-perf[perf$split_id==sid & perf$metric==m,,drop=FALSE]
    if ("repetition" %in% key_cols) z<-z[z$repetition==keys$repetition[[j]],,drop=FALSE]
    if(!nrow(z))next; z$rank<-rank(if(dirs[[m]]=="maximize")-z$value else z$value,ties.method="average",na.last="keep")
    rows[[length(rows)+1L]]<-z[c("candidate","split_id","metric","rank")]
  }
  rr<-do.call(rbind,rows); if(is.null(rr)||!nrow(rr))return(data.frame())
  out<-do.call(rbind,lapply(split(rr,interaction(rr$candidate,rr$metric,drop=TRUE)),function(z)data.frame(candidate=z$candidate[[1]],metric=z$metric[[1]],mean_rank=mean(z$rank,na.rm=TRUE),sd_rank=stats::sd(z$rank,na.rm=TRUE),n=nrow(z),stringsAsFactors=FALSE)))
  rownames(out)<-NULL;out
}

.smf_benchmark_wide <- function(summary) {
  if(!nrow(summary))return(data.frame())
  out <- reshape(summary[c("candidate","metric","mean")], idvar="candidate", timevar="metric", direction="wide", v.names="mean")
  names(out) <- sub("^mean\\.", "", names(out))
  out
}

#' Recompute an explicit scientific benchmark decision rule
#' @export
smf_decide_benchmark <- function(result, decision_rule) {
  if(!S7::S7_inherits(result,BenchmarkResult)) .smf_abort("BENCHMARK_RESULT_REQUIRED","result must be a BenchmarkResult.",class="smf_benchmark_error")
  metrics<-.smf_benchmark_metrics(result@benchmark_spec,result@spec); dirs<-.smf_objective_directions(metrics); obj<-names(dirs)
  wide<-.smf_benchmark_wide(result@summary); if(!nrow(wide))return(NULL)
  smf_select_compromise(wide,obj,dirs,decision_rule)
}

#' Benchmark multiple candidate models on identical design-aware resamples
#' @export
smf_benchmark <- function(spec, data, benchmark, resamples=NULL, override=FALSE) {
  .smf_tuning_guard(data); metrics<-.smf_benchmark_metrics(benchmark,spec)
  supplied_resamples<-!is.null(resamples)
  warnings<-list()
  # B8: each repetition must bring new resampling information. When the
  # resamples are generated here, regenerate them per repetition with an
  # offset seed (repetition 1 keeps the declared seed, so single-repetition
  # results are unchanged). Supplied resamples cannot be regenerated: the
  # same splits are reused, identical repetitions are collapsed in the
  # summary, and the reuse is warned about instead of narrowing the CI.
  resamples_by_rep<-list()
  if(!supplied_resamples) {
    rspec<-benchmark@resampling %||% spec@resampling
    if(is.null(rspec)||rspec@method=="external") .smf_abort("BENCHMARK_RESAMPLING_INVALID","Benchmarking requires non-final-test development resampling.",class="smf_leakage_error")
    for(rep in seq_len(benchmark@repetitions)) {
      rspec_rep<-ResamplingSpec(method=rspec@method,train_prop=rspec@train_prop,strata=rspec@strata,
        n_splits=rspec@n_splits,n_repeats=rspec@n_repeats,seed=as.integer(rspec@seed+rep-1L),
        inner=rspec@inner,parameters=rspec@parameters)
      resamples_by_rep[[rep]]<-smf_make_resampler(data,rspec_rep,spec@design,spec@task,override)
    }
    resamples<-resamples_by_rep[[1]]
  } else {
    resamples_by_rep<-rep(list(resamples),benchmark@repetitions)
    if(benchmark@repetitions>1L) {
      warnings<-c(warnings,list(.smf_benchmark_warning(
        "BENCHMARK_REPETITIONS_SHARE_RESAMPLES",
        paste0("repetitions=",benchmark@repetitions," with supplied resamples reuses the same splits in every repetition; ",
               "identical repetitions are collapsed in the summary and do not narrow the interval. ",
               "Omit resamples to regenerate fresh resamples per repetition."),
        evidence=list(repetitions=benchmark@repetitions,resamples_supplied=TRUE))))
    }
  }
  if (!S7::S7_inherits(resamples, ResampleCollection)) .smf_abort("BENCHMARK_RESAMPLES_INVALID", "resamples must be a ResampleCollection.", class="smf_benchmark_error")
  if (identical(resamples@method, "external")) .smf_abort("EXTERNAL_TEST_IN_BENCHMARK", "Scientific model-development benchmarks cannot consume final external validation folds.", class="smf_leakage_error")
  perf<-list(); comp<-list(); idx<-0L
  for(rep in seq_len(benchmark@repetitions)) for(nm in names(benchmark@candidates)) {
    model<-benchmark@candidates[[nm]]; if(!.smf_is_s7(model)||S7::S7_class(model)@name!="ModelSpec") .smf_abort("BENCHMARK_CANDIDATE_INVALID",paste0("Candidate ",nm," is not a ModelSpec."),class="smf_benchmark_error")
    sp<-.smf_replace_model(spec,model,metrics); started<-proc.time()[[3]]; rr<-smf_resample_experiment(sp,data,resamples_by_rep[[rep]],override); total<-proc.time()[[3]]-started
    z<-rr@metrics; z$candidate<-nm; z$repetition<-rep; idx<-idx+1L; perf[[idx]]<-z
    comp[[idx]]<-data.frame(candidate=nm,repetition=rep,total_time=as.numeric(total),n_folds=length(resamples_by_rep[[rep]]@splits),stringsAsFactors=FALSE)
  }
  perf<-do.call(rbind,perf); summary<-.smf_benchmark_summary(perf,metrics)
  uncertainty<-summary[c("candidate","metric","se","lower","upper","n","n_repetitions","n_folds","ci_basis")]
  rep_hashes<-vapply(resamples_by_rep,function(z)z@manifest_hash,character(1))
  identical_splits<-length(unique(rep_hashes))==1L && benchmark@repetitions>1L
  if(any(summary$n_repetitions<summary$n_repetitions_requested)) {
    warnings<-c(warnings,list(.smf_benchmark_warning(
      "BENCHMARK_DUPLICATE_REPETITIONS_COLLAPSED",
      paste0("Some repetitions produced identical per-split values and were collapsed to ",
             max(summary$n_repetitions)," effective repetition(s) in the summary; ",
             "duplicate repetitions do not inflate n or narrow the interval."),
      evidence=list(repetitions_requested=benchmark@repetitions,
                    effective_repetitions=sort(unique(summary$n_repetitions)),
                    identical_split_hashes=identical_splits))))
  }
  compute<-do.call(rbind,comp)
  stability<-.smf_benchmark_rank_stability(perf,metrics,collapse_duplicate_repetitions=identical_splits)
  dirs<-.smf_objective_directions(metrics); obj<-names(dirs); wide<-.smf_benchmark_wide(summary)
  pareto<-if(length(obj)>1L&&nrow(wide))smf_pareto_front(wide,obj,dirs)else wide
  decision<-if(is.null(benchmark@decision_rule))NULL else smf_select_compromise(if(length(obj)>1L)pareto else wide,obj,dirs,benchmark@decision_rule)
  BenchmarkResult(spec=spec,benchmark_spec=benchmark,resamples=resamples,performance=perf,summary=summary,uncertainty=uncertainty,compute=compute,stability=stability,pareto=pareto,decision=decision,warnings=warnings,
    provenance=list(shared_resampling_hash=resamples@manifest_hash,resampling_hashes=rep_hashes,
      repetitions_requested=benchmark@repetitions,resamples_regenerated_per_repetition=!supplied_resamples,
      no_universal_winner=is.null(benchmark@decision_rule),decision_rule=benchmark@decision_rule,final_test_used=FALSE))
}
