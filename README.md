# sciModelFlowR

**Design-aware scientific modeling workflows in R** — data auditing and
leakage safeguards, scientific design declarations, design-aware
resampling, deterministic and probabilistic modeling, tuning,
benchmarking, explainability, Deep Learning, Bayesian and conformal
inference, typed uncertainty, tracking, persistence, deployment,
scalable inference, protected external validation, and publication
reporting, connected through package-native contracts.

The package exports **270 functions**. The 246-symbol public API frozen
at 1.0.0 is preserved; 24 post-freeze exports add publication tables
(`tidy()`/`glance()`/`smf_table()`), graphics (`theme_smf()`,
`autoplot()` methods, Okabe–Ito palette scales), bootstrap diagnostics
and .632/selection-stability/coverage tools, Bayesian effect/R²/prior-
sensitivity/SBC/LOO diagnostics, CORP calibration decomposition,
jackknife+ and coverage-simulation conformal tools, and an
applicability-domain diagnostic.

Two rules run through the whole package: **uncertainty is labelled or
its absence is declared** (never silently merged or dropped), and
**optional backends are guarded, never silently substituted** — when a
backend such as brms, torch or mlr3 is not installed, the call fails
closed or uses a clearly labelled native equivalent.

> Status: version 1.1.0. Not on CRAN.
> The distributed Gold datasets are synthetic software-validation and
> teaching fixtures, not empirical field evidence. All examples below
> use simulated data with known truth or a Gold fixture, and were run
> in isolation against this version (`EXAMPLE_OK 8/8`).

## Installation

Minimal installation first — this installs only the hard dependencies
(`S7`, `ggplot2`, `tibble`, `tinytable`, `cli`, `digest`, `jsonlite`,
`rlang`, `withr`, `yaml`):

```r
# Option 1: remotes (minimal)
remotes::install_github("wep69/sciModelFlowR")

# Option 2: pak (minimal)
pak::pak("wep69/sciModelFlowR")
```

Optional backends (brms/Stan, torch/keras3, mlr3, tidymodels,
DALEX/iml/fastshap, mlflow/pins/vetiver/plumber, arrow, ...) live in
`Suggests`. Installing all of them is a **heavy, declared option** —
expect a long download/compile, including Stan and torch toolchains:

```r
# Heavy option: also installs every Suggests backend
remotes::install_github("wep69/sciModelFlowR", dependencies = TRUE)
# or: pak::pak("wep69/sciModelFlowR", dependencies = TRUE)
```

Check the installation and explore what is available:

```r
library(sciModelFlowR)
smf_doctor()            # environment and backend report
smf_list_datasets()     # 25 synthetic Gold fixtures
head(smf_api_catalog()) # the 246 frozen 1.0.0 exports, by category
smf_backend_matrix()    # which optional backends are present
```

Recommended scientific sequence:

**question → design → audit → protected domains → design-aware
resampling → training-only learning → baseline → justified complexity →
diagnostics → typed uncertainty → explanation stability → external
validation → reporting → reproducibility manifest**

## Examples

Eight self-contained examples. Each runs as-is after installation
(figures are written to `figs/`), prints its result table, and states
what the numbers do and do not support.


### Example 1 — Audit first: planted leakage blocks, missingness is counted

A post-outcome copy of the target (`yield_copy`) and 8 planted missing
rainfall values. The audit counts missingness per variable and the
leakage detector returns a **blocking** record — a managed experiment
with this predictor stops instead of reporting a spuriously perfect fit.

```r
library(sciModelFlowR); library(ggplot2)
set.seed(42); n <- 120
d <- data.frame(obs_id = 1:n, field = rep(1:12, each = 10),
                nitrogen = rnorm(n, 120, 30), rainfall = rnorm(n, 800, 120))
d$yield <- 2 + 0.03 * d$nitrogen + 0.004 * d$rainfall + rnorm(n, 0, 0.8)
d$yield_copy <- d$yield                       # planted post-outcome leak
d$rainfall[sample(n, 8)] <- NA                # planted missingness
spec <- smf_data_spec("yield", c("nitrogen", "rainfall", "yield_copy"),
                      id_column = "obs_id")
design <- smf_design_spec(id_column = "obs_id", group_columns = "field")
audit <- smf_audit_data(d, spec, design)
print(tidy(audit))                            # missingness table
leak <- smf_detect_leakage(d, spec, design)[[1]]
cat(leak@severity, leak@code, "-", leak@message, "\n")
p <- ggplot(tidy(audit), aes(variable, fraction_missing)) +
  geom_col(fill = "#0072B2", width = 0.6) +
  labs(x = NULL, y = "Fraction missing",
       title = "Missingness audit (planted leak is blocking, not plotted)") +
  theme_smf_pub()
ggsave("figs/fig01-audit.png", p, width = 7, height = 4.2, dpi = 200)
cat("EXAMPLE_OK 1\n")
```

| variable | n_missing | fraction_missing |
|---|---:|---:|
| obs_id | 0 | 0.000 |
| field | 0 | 0.000 |
| nitrogen | 0 | 0.000 |
| rainfall | 8 | 0.067 |
| yield | 0 | 0.000 |
| yield_copy | 0 | 0.000 |

`blocking LEAKAGE_EXACT_TARGET_COPY — Predictor 'yield_copy' is a
deterministic or near-deterministic copy of target 'yield'.`

![Bar chart of fraction missing by variable; only rainfall is above zero, at 0.067 (8 of 120 rows).](figs/fig01-audit.png)

**Reading.** Missingness is a counted fact, leakage is a blocking
decision: remove post-outcome/target-derived variables or correct the
schema before any modeling. The audit does not impute or delete
anything silently.

### Example 2 — A design-aware experiment with training-only preprocessing

The synthetic Gold linear-regression fixture (n = 240). The spec
declares task, data, design, preprocessing, resampling, model and
metrics before fitting; median imputation and centering/scaling are
learned on the 192 training rows only and applied to the 48 held-out
rows.

```r
library(sciModelFlowR); library(ggplot2)
d <- smf_load_dataset("gold_linear_regression")   # synthetic Gold fixture, n = 240
spec <- smf_experiment_spec(
  task = smf_task_spec("regression", "yield"),
  data = smf_data_spec("yield", c("nitrogen", "rainfall", "soil_n"),
                       id_column = "obs_id"),
  design = smf_design_spec(id_column = "obs_id"),
  preprocessing = smf_preprocess_spec("median", center = TRUE, scale = TRUE),
  resampling = smf_resampling_spec("holdout", train_prop = 0.8, seed = 260915L),
  model = smf_model_spec("linear_regression", "stats"),
  metrics = list(smf_metric_spec("rmse"), smf_metric_spec("mae"),
                 smf_metric_spec("rsq")),
  reproducibility = smf_reproducibility_spec(260915L))
fit <- smf_fit_experiment(spec, d)   # preprocessing learned on training rows only
print(tidy(fit))                     # held-out metrics (n = 48)
p <- autoplot(fit)                   # observed vs predicted, identity line
cat(attr(p, "smf_alt_text"), "\n")
ggsave("figs/fig02-experiment.png", p, width = 7, height = 4.6, dpi = 200)
cat("EXAMPLE_OK 2\n")
```

| metric | value | direction | n |
|---|---:|---|---:|
| rmse | 3.83 | minimize | 48 |
| mae | 3.16 | minimize | 48 |
| rsq | 0.877 | maximize | 48 |

![Observed versus predicted scatter, 48 points, dashed identity line. Point predictions only; no prediction interval is drawn unless stored separately.](figs/fig02-experiment.png)

**Reading.** Held-out R² = 0.877 with RMSE 3.83 on 48 untouched rows.
The plot draws point predictions only and says so in its caption —
prediction intervals are a separate, typed quantity (Example 5), not
decoration added to a scatter plot.

### Example 3 — Cluster bootstrap that respects the declared design

24 fields × 10 observations, with a field effect (SD 1.5) on top of
within-field noise (SD 2). Because the design declares `field` as the
grouping unit, an IID case bootstrap is refused; the cluster bootstrap
resamples whole fields.

```r
library(sciModelFlowR); library(ggplot2)
set.seed(7)  # clustered truth: field effect SD 1.5, within-field SD 2, mean 5
d <- data.frame(id = 1:240, field = rep(1:24, each = 10),
                y = rep(rnorm(24, 0, 1.5), each = 10) + rnorm(240, 5, 2))
design <- smf_design_spec(id_column = "id", group_columns = "field")
spec <- smf_bootstrap_spec("cluster", n_resamples = 999,
                           sampling_unit = "field",
                           interval = "percentile", seed = 11L)
boot <- smf_bootstrap(d, spec,
                      function(z) c(mean = mean(z$y), sd = sd(z$y)), design)
print(tidy(boot)[, c("statistic", "estimate", "boot_se", "mcse_mean",
                     "lower", "upper", "level", "B_success", "B_failed")])
p <- autoplot(boot)
cat(attr(p, "smf_alt_text"), "\n")
ggsave("figs/fig03-bootstrap.png", p, width = 7, height = 4.6, dpi = 200)
cat("EXAMPLE_OK 3\n")
```

| statistic | estimate | boot_se | mcse_mean | 95% percentile CI | B success/failed |
|---|---:|---:|---:|---|---|
| mean | 5.72 | 0.369 | 0.012 | [5.03, 6.45] | 999/0 |
| sd | 2.58 | 0.165 | 0.005 | [2.23, 2.84] | 999/0 |

![Bootstrap distributions for 2 statistics from 999 successful replicates; 0 failed. Bootstrap percentile interval at level 0.950 under the declared cluster scheme; MCSE refers to the bootstrap mean, not to interval endpoints.](figs/fig03-bootstrap.png)

**Reading.** The interval for the mean, [5.03, 6.45], is wide because
the effective sample is closer to 24 fields than to 240 rows — exactly
what the design declaration is for. MCSE (0.012) quantifies Monte Carlo
error of the bootstrap mean, not of the interval endpoints.

### Example 4 — Calibration: CORP decomposition isolates miscalibration

Two forecasts of the same events (n = 2000): the true probabilities and
an under-confident, shrunk version with identical ranking. The CORP
decomposition Brier = MCB − DSC + UNC (isotonic/PAV recalibration, no
arbitrary bins) separates miscalibration (MCB) from discrimination
(DSC) and uncertainty (UNC).

```r
library(sciModelFlowR); library(ggplot2)
set.seed(3); n <- 2000
eta <- rnorm(n); p_true <- plogis(1.2 * eta)
y <- ifelse(rbinom(n, 1, p_true) == 1, "b", "a")
p_shrunk <- plogis(0.45 * 1.2 * eta)   # same ranking, under-confident
corp <- list(shrunk = smf_calibration_corp(y, cbind(a = 1 - p_shrunk, b = p_shrunk)),
             true   = smf_calibration_corp(y, cbind(a = 1 - p_true,   b = p_true)))
tab <- do.call(rbind, lapply(names(corp), function(k)
  data.frame(forecast = k, corp[[k]]$decomposition)))
print(tab)   # Brier = MCB - DSC + UNC, identity exact
rel <- do.call(rbind, lapply(names(corp), function(k)
  data.frame(forecast = k, corp[[k]]$reliability)))
p <- ggplot(rel, aes(mean_probability, observed_frequency,
                     colour = forecast, size = n)) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed") +
  geom_point(alpha = 0.75) + scale_colour_smf() +
  labs(x = "Mean forecast probability (PAV block)", y = "Observed frequency",
       title = "CORP reliability blocks: shrunk vs true probabilities") +
  theme_smf_pub()
ggsave("figs/fig04-calibration.png", p, width = 7, height = 4.6, dpi = 200)
cat("EXAMPLE_OK 4\n")
```

| forecast | Brier | MCB | DSC | UNC | identity residual |
|---|---:|---:|---:|---:|---:|
| shrunk | 0.206 | 0.0176 | 0.0618 | 0.250 | 0 |
| true | 0.192 | 0.0038 | 0.0618 | 0.250 | 0 |

![Reliability blocks from isotonic recalibration: mean forecast probability versus observed frequency for shrunk and true probabilities, point size proportional to block count, dashed diagonal for perfect calibration.](figs/fig04-calibration.png)

**Reading.** DSC is identical (0.0618) because ranking did not change;
MCB drops from 0.0176 to 0.0038 for the true probabilities, isolating
the calibration defect. The identity holds exactly (residual 0). Even
true probabilities show MCB > 0 in a finite sample — MCB is an estimate,
not a verdict of perfect calibration.

### Example 5 — Split-conformal intervals with honest coverage accounting

Heteroscedastic truth (noise SD grows with |x|), 600 calibration and
600 test points, nominal 90% split-conformal intervals around the true
mean function. Coverage is reported with its Monte Carlo SE and a
Wilson interval, overall and by group.

```r
library(sciModelFlowR); library(ggplot2)
set.seed(5)  # heteroscedastic truth: sd grows with |x|
mk <- function(n) { x <- rnorm(n); mu <- 2 * sin(x)
  data.frame(x = x, mu = mu, y = mu + rnorm(n, 0, 0.4 + 0.5 * abs(x)),
             grp = ifelse(x > 0, "x > 0", "x <= 0")) }
cal <- mk(600); tst <- mk(600)
obj <- smf_conformal_fit(cal$y, cal$mu,
                         spec = smf_conformal_spec(method = "split", level = 0.90))
pred <- smf_conformal_predict(obj, prediction = tst$mu)
print(smf_conformal_coverage(tst$y, pred))       # marginal coverage + Wilson CI
print(smf_conformal_diagnose(obj, tst$y, pred, group = tst$grp)$by_group)
o <- order(tst$mu)[seq(1, 600, by = 6)]           # every 6th, for legibility
plot_df <- data.frame(mu = tst$mu[o], y = tst$y[o],
                      lo = pred$.pred_lower[o], hi = pred$.pred_upper[o])
plot_df$covered <- plot_df$y >= plot_df$lo & plot_df$y <= plot_df$hi
p <- ggplot(plot_df, aes(mu, y, colour = covered)) +
  geom_linerange(aes(ymin = lo, ymax = hi), alpha = 0.35) +
  geom_point(size = 1.4) + scale_colour_smf() +
  labs(x = "Point prediction", y = "Observed y",
       title = "Split-conformal 90% intervals (100 of 600 test points)") +
  theme_smf_pub()
ggsave("figs/fig05-conformal.png", p, width = 7, height = 4.6, dpi = 200)
cat("EXAMPLE_OK 5\n")
```

| scope | n | coverage | MCSE | 95% Wilson CI / flag |
|---|---:|---:|---:|---|
| overall | 600 | 0.900 | 0.012 | [0.873, 0.922], mean width 2.77 |
| x ≤ 0 | 290 | 0.893 | 0.018 | undercoverage flag: FALSE |
| x > 0 | 310 | 0.906 | 0.017 | undercoverage flag: FALSE |

![Split-conformal 90% intervals for 100 of 600 test points: vertical interval lines around each point prediction, observed values as points, points outside their interval coloured black.](figs/fig05-conformal.png)

**Reading.** Marginal coverage is exactly 0.900 at nominal 0.90, and
the Wilson interval [0.873, 0.922] shows the precision that n = 600
buys. Group coverages (0.893 / 0.906) are diagnostics: the conformal
guarantee is marginal, and the output labels it as such — conditional
coverage is never implied.

### Example 6 — Bayesian effects with HDI, pd, declared ROPE and prior sensitivity

Conjugate Gaussian linear model, known truth intercept 1, slope 1.7,
σ = 1.2 (n = 120). Effects report median, 95% HDI, probability of
direction (pd), ESS and MCSE; %ROPE and the ROPE decision appear only
because a ROPE was declared — without one, the absence is recorded
instead of a default being invented.

```r
library(sciModelFlowR); library(ggplot2)
set.seed(1); n <- 120; x <- rnorm(n)
dat <- data.frame(x = x, y = 1 + 1.7 * x + rnorm(n, 0, 1.2))  # known truth
fit <- smf_bayes_fit(y ~ x, dat,
                     bayesian = smf_bayesian_spec(draws = 4000L, seed = 2L))
eff <- smf_bayes_effects(fit, rope = c(-0.1, 0.1))
print(eff[, c("variable", "median", "hdi95_lo", "hdi95_hi", "pd", "ess",
              "mcse_mean", "pct_rope", "rope_decision")])
print(smf_bayes_r2(fit)[, c("quantity", "median", "hdi95_lo", "hdi95_hi")])
sens <- smf_bayes_prior_sensitivity(fit, ndraws = 2000L)
cat("prior-sensitivity rows flagged:", sum(sens$flagged), "of", nrow(sens), "\n")
p <- ggplot(eff, aes(median, variable)) +
  geom_vline(xintercept = 0, linetype = "dashed") +
  geom_linerange(aes(xmin = hdi95_lo, xmax = hdi95_hi), linewidth = 1.1,
                 colour = "#0072B2") +
  geom_point(size = 2.6, colour = "#0072B2") +
  labs(x = "Posterior median with 95% HDI", y = NULL,
       title = "Conjugate Bayesian linear model (truth: 1, 1.7, sigma 1.2)") +
  theme_smf_pub()
ggsave("figs/fig06-bayes.png", p, width = 7, height = 4.2, dpi = 200)
cat("EXAMPLE_OK 6\n")
```

| variable | median | 95% HDI | pd | ESS | %ROPE | decision |
|---|---:|---|---:|---:|---:|---|
| (Intercept) | 0.922 | [0.695, 1.147] | 1 | 3674 | 0 | reject (HDI outside ROPE) |
| x | 1.716 | [1.479, 1.976] | 1 | 3703 | 0 | reject (HDI outside ROPE) |
| sigma | 1.224 | [1.077, 1.380] | 1 | 3794 | 0 | reject (HDI outside ROPE) |

Bayesian R² (in-sample, labelled as such): median 0.606, 95% HDI
[0.509, 0.690]. Prior sensitivity (exact refits scaling `beta_sd` and
`sigma_rate` by 0.5×/2×): 0 of 12 rows flagged.

![Forest plot of posterior medians with 95% HDI for intercept, slope and sigma; dashed line at zero; all intervals lie above zero and contain the true values 1, 1.7 and 1.2.](figs/fig06-bayes.png)

**Reading.** Every HDI contains its true value; pd = 1 is reported as
a posterior probability, never converted into a p-value. Prior
sensitivity is an exact-refit diagnostic and is declared as not being
priorsense; the brms backend, when installed, is the route to general
Bayesian models.

### Example 7 — Explanation with stability: permutation importance and ALE

Same Gold fixture and linear model as Example 2. Permutation
importance (20 repeats, RMSE increase) ranks the predictors; the ALE
curve shows how the nitrogen effect accumulates across its range.

```r
library(sciModelFlowR); library(ggplot2)
d <- smf_load_dataset("gold_linear_regression")
spec <- smf_experiment_spec(
  task = smf_task_spec("regression", "yield"),
  data = smf_data_spec("yield", c("nitrogen", "rainfall", "soil_n"),
                       id_column = "obs_id"),
  model = smf_model_spec("linear_regression", "stats"))
fit <- smf_fit_experiment(spec, d)
imp <- smf_permutation_importance(fit, d, n_repeats = 20L, seed = 9L)
print(imp[, c("feature", "importance", "sd", "n_repeats", "metric")])
ale <- smf_ale(fit, d, "nitrogen", bins = 10L)
print(ale)
p <- ggplot(ale, aes(value, effect)) +
  geom_hline(yintercept = 0, linetype = "dashed") +
  geom_line(colour = "#0072B2", linewidth = 1) +
  geom_point(colour = "#0072B2", size = 2.2) +
  labs(x = "Nitrogen (bin centre)", y = "ALE effect on predicted yield",
       title = "Accumulated local effects: nitrogen (associational, not causal)") +
  theme_smf_pub()
ggsave("figs/fig07-explain.png", p, width = 7, height = 4.6, dpi = 200)
cat("EXAMPLE_OK 7\n")
```

| feature | importance (ΔRMSE) | SD across repeats |
|---|---:|---:|
| nitrogen | 9.34 | 0.33 |
| rainfall | 0.63 | 0.08 |
| soil_n | 0.33 | 0.06 |

ALE for nitrogen rises from −12.5 at ≈11 kg/ha to +13.6 at ≈171 kg/ha
(10 bins, 24 observations each), crossing zero near 85 kg/ha.

![Accumulated local effects of nitrogen on predicted yield: a rising, near-linear curve from -12.5 to +13.6 across the nitrogen range, dashed zero line.](figs/fig07-explain.png)

**Reading.** Nitrogen dominates this synthetic fixture by an order of
magnitude, and the repeat SD (0.33) shows the ranking is stable, not a
single-shuffle artefact. ALE and importance are associational
descriptions of the fitted model — the figure title and the package's
interpretation tables state that they are not causal effects.

### Example 8 — Applicability domain and typed uncertainty decomposition

150 new points from the training distribution and 50 shifted in
nitrogen (mean 260 vs 120), by design. The applicability diagnostic
(standardized nearest-neighbour distance; declared as not CAST AOA/DI)
flags points outside the domain — it signals, never removes. A typed
variance decomposition keeps aleatoric and epistemic components
labelled.

```r
library(sciModelFlowR); library(ggplot2)
set.seed(8)
train <- data.frame(nitrogen = rnorm(300, 120, 30), rainfall = rnorm(300, 800, 120),
                    soil_n = rnorm(300, 2, 0.4))
new <- data.frame(nitrogen = rnorm(200, c(rep(120, 150), rep(260, 50)), 30),
                  rainfall = rnorm(200, 800, 120), soil_n = rnorm(200, 2, 0.4))
aoa <- smf_applicability_domain(train, new)   # 50 of 200 shifted by design
cat(attr(aoa, "smf_method"), "\n")
print(data.frame(subset = c("in-domain by design", "shifted by design"),
                 n = c(150L, 50L),
                 flagged_outside = c(sum(aoa$outside_domain[1:150]),
                                     sum(aoa$outside_domain[151:200]))))
u <- smf_uncertainty_decompose(aleatoric = 1.44, epistemic = 0.25,
                               method = "variance_addition", identified = TRUE)
print(tidy(u))   # total variance 1.69, components labelled, never merged silently
aoa$subset <- rep(c("in-domain", "shifted"), c(150, 50))
p <- ggplot(aoa, aes(distance_ratio, fill = subset)) +
  geom_histogram(bins = 30, alpha = 0.8, position = "identity") +
  geom_vline(xintercept = 1, linetype = "dashed") +
  scale_fill_smf() +
  labs(x = "Nearest-neighbour distance / applicability threshold", y = "Count",
       title = "Applicability domain: shifted points cross the threshold") +
  theme_smf_pub()
ggsave("figs/fig08-applicability.png", p, width = 7, height = 4.6, dpi = 200)
cat("EXAMPLE_OK 8\n")
```

| subset | n | flagged outside domain |
|---|---:|---:|
| in-domain by design | 150 | 6 |
| shifted by design | 50 | 50 |

Uncertainty decomposition (`variance_addition`, identified): aleatoric
1.44 + epistemic 0.25 = total 1.69.

![Histogram of nearest-neighbour distance divided by the applicability threshold, split by in-domain and shifted subsets, dashed line at ratio 1; shifted points lie almost entirely above the threshold.](figs/fig08-applicability.png)

**Reading.** All 50 shifted points are flagged; 6 of 150 in-domain
points (4%) also cross the 95th-percentile threshold, which is the
expected false-flag rate of that threshold, not an error. Flagged
points stay in the data with their flag — extrapolation decisions
remain the analyst's, now with evidence attached.


## Documentation and further material

- **Cheatsheet** (270/270 exports, signatures from `formals()`):
  `inst/cheatsheet/sciModelFlowR-cheatsheet.pdf` / `.html`.
- **Vignettes** v00–v27 walk from foundations to complete workflows
  (agronomy/soil, spectroscopy/phenotyping, spatial/environmental,
  protected external validation, API catalog, migration).
- `smf_api_catalog()` lists the 246 frozen 1.0.0 exports;
  `inst/metadata/API_FREEZE_1.0.0.csv` is the stable 1.x contract.
  Deprecation follows `DEPRECATION_POLICY.md`.

## Certification status and limitations

- The native core (audit, design, resampling, bootstrap, calibration,
  conformal, conjugate Bayesian, explainability, reporting) runs with
  only the hard dependencies above.
- Optional backends (brms/Stan, torch/keras3, mlr3/tidymodels, DALEX/
  iml/fastshap, mlflow/pins/vetiver/plumber, arrow) are exercised where
  installed and fail closed where absent; they are not certified in
  environments where they were not run. GPU/CUDA and ONNX export have
  their own declared status in the validation record.
- Native equivalents are labelled as such (e.g. applicability domain is
  not CAST AOA/DI; prior sensitivity is not priorsense; CORP is the
  native isotonic decomposition).
- The package is **not claimed CRAN-ready**. Gold datasets are synthetic
  fixtures for software validation and teaching, not field evidence.

## License

BSD 3-Clause + file LICENSE.
