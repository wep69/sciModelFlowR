.smf_cal_truth_factor <- function(truth,prob) factor(truth,levels=colnames(prob))

# Matrix-safe clipping for calibration (B6): .smf_clip_prob() coerces with
# as.numeric() and flattens matrices, which broke multinomial calibration
# (ncol() of the flattened log-ratio vector is NULL). Keep dimensions and
# dimnames here; the fix is local to calibration by design.
.smf_clip_prob_matrix <- function(p, eps=1e-15) {
  p <- as.matrix(p)
  out <- pmin(pmax(p, eps), 1 - eps)
  dim(out) <- dim(p); dimnames(out) <- dimnames(p)
  out
}

# Log-probability contrasts against the last (reference) class, row-wise:
# zz[i, k] = log(p[i, k] / p[i, ref]). sweep() over rows makes the
# reference subtraction explicit instead of relying on recycling.
.smf_cal_log_ratios <- function(prob) {
  prob <- .smf_clip_prob_matrix(prob)
  ref <- ncol(prob)
  zz <- sweep(log(prob[, seq_len(ref - 1L), drop=FALSE]), 1L, log(prob[, ref]), "-")
  colnames(zz) <- paste0("lp_", seq_len(ncol(zz)))
  zz
}

#' Estimate a calibration model without using final test labels
#' @export
smf_calibrate <- function(truth,probabilities,spec=smf_calibration_spec("platt"),training_data=NULL) {
  if(!S7::S7_inherits(spec,CalibrationSpec)) cli::cli_abort("{.arg spec} must be a CalibrationSpec.")
  prob<-as.matrix(probabilities); .smf_validate_prob_matrix(prob,truth)
  truth<-.smf_cal_truth_factor(truth,prob); method<-spec@method
  if(method=="none") model<-NULL
  else if(method=="platt") {
    if(ncol(prob)!=2L) .smf_abort("PLATT_BINARY_ONLY","Platt calibration in 0.3.0 is restricted to binary classification; use multinomial or isotonic for multiclass.",class="smf_calibration_error")
    pos<-levels(truth)[[2]]; score<-stats::qlogis(.smf_clip_prob(prob[,pos])); y<-as.integer(truth==pos)
    model<-stats::glm(y~score,family=stats::binomial())
  } else if(method=="isotonic") {
    # stats::isoreg() runs PAVA in input order and is only meaningful for
    # nondecreasing x: fit on score-ordered pairs (derived fix 1.0.0+).
    model<-lapply(colnames(prob),function(cl){o<-order(prob[,cl]); z<-stats::isoreg(prob[o,cl],as.integer(truth[o]==cl)); oo<-order(z$x); list(x=z$x[oo],yf=z$yf[oo])}); names(model)<-colnames(prob)
  } else if(method=="multinomial") {
    if(!requireNamespace("nnet",quietly=TRUE)) .smf_abort("NNET_MISSING","Package 'nnet' is required for multinomial calibration.",class="smf_capability_error")
    zz<-.smf_cal_log_ratios(prob); d<-data.frame(.truth=truth,zz,check.names=FALSE)
    model<-nnet::multinom(.truth~.,data=d,trace=FALSE)
  } else if(method=="beta") {
    .smf_abort("BETA_CALIBRATION_ADAPTER_ONLY","Beta calibration is declared but requires the optional probably/betacal adapter and is not selected automatically in 0.3.0.",class="smf_capability_error")
  }
  diag<-smf_calibration_report(truth,prob,bins=spec@bins)
  CalibrationResult(method=method,source=spec@source,model=model,class_levels=colnames(prob),positive_label=if(ncol(prob)==2L)colnames(prob)[[2]] else NULL,training_hash=if(is.null(training_data)) smf_hash(list(truth=as.character(truth),prob=prob)) else smf_data_hash(training_data),n=as.integer(length(truth)),diagnostics=diag,warnings=list())
}

#' Apply an estimated calibration model
#' @export
smf_apply_calibration <- function(calibration,probabilities) {
  if(!S7::S7_inherits(calibration,CalibrationResult)) cli::cli_abort("{.arg calibration} must be a CalibrationResult.")
  p<-as.matrix(probabilities)
  if(!is.numeric(p) || any(!is.finite(p)) || any(p<0) || any(p>1)) cli::cli_abort("{.arg probabilities} must be finite values in [0, 1].")
  colnames(p)<-colnames(p) %||% calibration@class_levels
  if(!identical(colnames(p),calibration@class_levels)) p<-p[,calibration@class_levels,drop=FALSE]
  if(calibration@method=="none") return(p)
  if(calibration@method=="platt") {
    pos<-calibration@positive_label; score<-stats::qlogis(.smf_clip_prob(p[,pos])); q<-as.numeric(stats::predict(calibration@model,newdata=data.frame(score=score),type="response")); out<-cbind(1-q,q); colnames(out)<-calibration@class_levels; return(out)
  }
  if(calibration@method=="isotonic") {
    out<-sapply(calibration@class_levels,function(cl){m<-calibration@model[[cl]]; stats::approx(m$x,m$yf,xout=p[,cl],rule=2,ties="ordered")$y}); out<-as.matrix(out); out[out<0]<-0; out[out>1]<-1; rs<-rowSums(out); zero<-rs==0
    # A degenerate all-zero row is not a distribution: keep the input row
    # (validated on the simplex upstream), else uniform (derived fix 1.0.0+).
    if(any(zero)) { out[zero,]<-p[zero,,drop=FALSE]; rs<-rowSums(out); still<-rs==0; if(any(still)) out[still,]<-1/ncol(out); rs<-rowSums(out) }
    renorm<-max(abs(rs-1))
    out<-out/rs; colnames(out)<-calibration@class_levels
    if(ncol(out)>2L && is.finite(renorm) && renorm>1e-8) {
      # One-vs-all isotonic recalibration need not sum to one; renormalizing
      # changes the forecast (audit item 32). Signal it and record it.
      rec<-smf_warning_record("CALIBRATION_OVR_RENORMALIZATION",
        "One-vs-all isotonic recalibrated probabilities did not sum to one and were renormalized; re-evaluate with a strictly proper scoring rule before validating the calibrator.",
        "warning",evidence=list(max_row_sum_deviation=renorm))
      .smf_signal_warning(rec); attr(out,"smf_warnings")<-list(rec)
    }
    return(out)
  }
  if(calibration@method=="multinomial") {
    zz<-.smf_cal_log_ratios(p)
    raw<-stats::predict(calibration@model,newdata=data.frame(zz,check.names=FALSE),type="probs")
    k<-length(calibration@class_levels)
    if(is.null(dim(raw))) {
      # nnet::multinom drops dimensions: binary probs are a vector of
      # P(second level); a single multiclass row is a named vector of
      # length k. Restore the n x k shape explicitly (B6).
      out<-if(k==2L) cbind(1-raw,raw) else matrix(raw,nrow=1L)
    } else out<-as.matrix(raw)
    if(!is.null(colnames(out)) && all(calibration@class_levels %in% colnames(out)))
      out<-out[,calibration@class_levels,drop=FALSE]
    out<-.smf_clip_prob_matrix(out); out<-out/rowSums(out)
    colnames(out)<-calibration@class_levels; return(out)
  }
  .smf_abort("CALIBRATION_APPLY_UNSUPPORTED","Calibration method cannot be applied.",class="smf_capability_error")
}
