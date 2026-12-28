test_that("tidy/glance/smf_table work on ExperimentResult", {
  d <- smf_load_dataset("gold_linear_regression")
  spec <- smf_experiment_spec(
    task=smf_task_spec("regression","yield"),
    data=smf_data_spec("yield",c("nitrogen","rainfall","soil_n"),id_column="obs_id"),
    design=smf_design_spec(id_column="obs_id"),
    preprocessing=smf_preprocess_spec("median",center=TRUE,scale=TRUE),
    resampling=smf_resampling_spec("holdout",train_prop=.8,seed=260915L),
    model=smf_model_spec("linear_regression","stats"),
    metrics=list(smf_metric_spec("rmse"),smf_metric_spec("mae")),
    reproducibility=smf_reproducibility_spec(260915L))
  r <- smf_fit_experiment(spec,d)
  td <- tidy(r); expect_true(tibble::is_tibble(td)); expect_equal(nrow(td),2L)
  expect_true(nzchar(attr(td,"smf_uncertainty")))
  gl <- glance(r); expect_equal(nrow(gl),1L)
  expect_true(tibble::is_tibble(tibble::as_tibble(r)))
  expect_true(is.data.frame(as.data.frame(r)))
  it <- smf_interpret_table(r); expect_match(attr(it,"smf_interpretation"),"not causal")
  tt <- smf_table(r); expect_true(inherits(tt,"tinytable"))
  md <- smf_table(r, format="markdown"); expect_true(is.character(md) && nzchar(md))
  expect_error(tidy(r, component="nope"))
})
test_that("ggplot2 and tinytable are hard dependencies", {
  dcf <- read.dcf(system.file("DESCRIPTION", package="sciModelFlowR"))
  expect_match(dcf[1,"Imports"], "ggplot2 \\(>= 4.0.5\\)")
  expect_match(dcf[1,"Imports"], "tinytable")
})
