\name{deep-learning-060}
\alias{deep-learning-060}
\alias{smf_dl_architecture}
\alias{smf_mlp}
\alias{smf_cnn1d}
\alias{smf_cnn2d}
\alias{smf_rnn}
\alias{smf_lstm}
\alias{smf_gru}
\alias{smf_tcn}
\alias{smf_transformer}
\alias{smf_vit}
\alias{smf_autoencoder}
\alias{smf_vae}
\alias{smf_transfer_learning}
\alias{smf_multimodal}
\alias{smf_multitask}
\alias{smf_dl_optimizer}
\alias{smf_dl_scheduler}
\alias{smf_dl_early_stopping}
\alias{smf_dl_device}
\alias{smf_dl_determinism}
\alias{smf_dl_mixed_precision}
\alias{smf_dl_train}
\alias{smf_dl_train_tensor}
\alias{smf_dl_predict}
\alias{smf_dl_predict_tensor}
\alias{smf_dl_checkpoint}
\alias{smf_dl_save_checkpoint}
\alias{smf_dl_load_checkpoint}
\alias{smf_dl_resume}
\alias{smf_dl_distributional_head}
\alias{smf_dl_mc_dropout}
\alias{smf_dl_ensemble}
\alias{smf_dl_predict_distribution}
\alias{smf_dl_interval}
\alias{smf_dl_uncertainty_decompose}
\alias{smf_dl_saliency}
\alias{smf_dl_integrated_gradients}
\alias{smf_dl_gradient_x_input}
\alias{smf_dl_gradcam}
\title{Deep Learning and probabilistic Deep Learning interfaces}
\usage{
smf_dl_architecture(kind, input_shape, output_dim = 1L, parameters = list(),
  modality = "tabular", task = "regression")
smf_mlp(input_dim, hidden = c(64L, 32L), output_dim = 1L, activation = "relu",
  dropout = 0, task = "regression")
smf_cnn1d(input_shape, channels = c(32L, 64L), kernel_size = 3L, output_dim = 1L,
  dropout = 0, task = "regression")
smf_cnn2d(input_shape, channels = c(16L, 32L), kernel_size = 3L, output_dim = 1L,
  dropout = 0, task = "regression")
smf_rnn(input_size, hidden_size = 64L, layers = 1L, output_dim = 1L,
  bidirectional = FALSE, task = "regression")
smf_lstm(input_size, hidden_size = 64L, layers = 1L, output_dim = 1L,
  bidirectional = FALSE, task = "regression")
smf_gru(input_size, hidden_size = 64L, layers = 1L, output_dim = 1L,
  bidirectional = FALSE, task = "regression")
smf_tcn(input_shape, channels = c(32L, 32L), kernel_size = 3L, dilation_base = 2L,
  output_dim = 1L, task = "regression")
smf_transformer(input_size, d_model = 64L, heads = 4L, layers = 2L, ff_dim = 128L,
  output_dim = 1L, task = "regression")
smf_vit(input_shape, patch_size = 16L, d_model = 128L, heads = 4L, layers = 4L,
  output_dim = 1L, task = "classification")
smf_autoencoder(input_dim, latent_dim = 8L, hidden = c(64L, 32L))
smf_vae(input_dim, latent_dim = 8L, hidden = c(64L, 32L), beta = 1)
smf_transfer_learning(base, output_dim = 1L, freeze_base = TRUE, unfreeze_last = 0L,
  task = "regression")
smf_multimodal(branches, fusion = c("concatenate", "sum"), hidden = 64L,
  output_dim = 1L, task = "regression")
smf_multitask(shared, heads, loss_weights = NULL)
smf_dl_optimizer(name = c("adam", "adamw", "sgd", "rmsprop"), lr = 0.001,
  weight_decay = 0, momentum = 0.9, parameters = list())
smf_dl_scheduler(name = c("none", "step", "cosine", "plateau"), parameters = list())
smf_dl_early_stopping(monitor = "validation_loss", mode = c("min", "max"),
  patience = 10L, min_delta = 0, restore_best = TRUE)
smf_dl_device(device = c("auto", "cpu", "cuda"))
smf_dl_determinism(mode = c("reproducible", "strict_cpu", "performance"),
  seed = 260915L)
smf_dl_mixed_precision(precision = c("float32", "mixed16", "float64"), device = "auto")
smf_dl_train(x, y, architecture = NULL, validation = NULL,
  validation_role = "analysis_validation", epochs = 100L, batch_size = 32L,
  optimizer = smf_dl_optimizer(), scheduler = smf_dl_scheduler(),
  early_stopping = smf_dl_early_stopping(), device = "auto", precision = "float32",
  seed = 260915L, gradient_clip = NULL, checkpoint = NULL, callbacks = list())
smf_dl_train_tensor(x, y, architecture, validation = NULL,
  validation_role = "analysis_validation", epochs = 100L, batch_size = 32L,
  optimizer = smf_dl_optimizer(), scheduler = smf_dl_scheduler(),
  early_stopping = smf_dl_early_stopping(), device = "auto", precision = "float32",
  seed = 260915L, gradient_clip = NULL, checkpoint = NULL, callbacks = list())
smf_dl_predict(object, newdata)
smf_dl_predict_tensor(object, x)
smf_dl_checkpoint(path, backend = "torch", metadata = list(), trusted = FALSE)
smf_dl_save_checkpoint(model, path, metadata = list())
smf_dl_load_checkpoint(checkpoint, model, trusted = FALSE, verify_hash = TRUE)
smf_dl_resume(object, checkpoint, trusted = FALSE, verify_hash = TRUE)
smf_dl_distributional_head(distribution = c("gaussian", "bernoulli", "categorical"),
  parameters = list())
smf_dl_mc_dropout(object, newdata, draws = 100L, seed = 260915L)
smf_dl_ensemble(x = NULL, y = NULL, architecture = NULL, fits = NULL,
  seeds = c(260915L, 260916L, 260917L), ...)
smf_dl_predict_distribution(object, newdata, method = c("ensemble", "mc_dropout",
  "gaussian_head"), draws = 100L, level = 0.95)
smf_dl_interval(distribution, level = 0.95)
smf_dl_uncertainty_decompose(distribution, aleatoric = NULL, level = 0.95)
smf_dl_saliency(object, x, target_index = 1L)
smf_dl_integrated_gradients(object, x, baseline = NULL, steps = 50L, target_index = 1L)
smf_dl_gradient_x_input(object, x, target_index = 1L)
smf_dl_gradcam(object, x, layer, target_index = 1L, activation_adapter = NULL)
}
\arguments{
\item{kind}{Task kind (for example regression) or architecture kind, depending on the function.}
\item{input_shape}{Input tensor shape declared for the architecture.}
\item{output_dim}{Output dimension declared for the architecture.}
\item{parameters}{Named list of additional method/backend parameters.}
\item{modality}{Data modality declared for the architecture (for example tabular).}
\item{task}{Task specification created by smf_task_spec(), or task name declared in an architecture/adapter.}
\item{input_dim}{Number of input features.}
\item{hidden}{Hidden-layer sizes.}
\item{activation}{Activation function name for hidden layers.}
\item{dropout}{Dropout probability declared in the architecture.}
\item{channels}{Number of convolutional channels per layer.}
\item{kernel_size}{Convolutional kernel size.}
\item{input_size}{Size of each input step/feature vector for recurrent or Transformer architectures.}
\item{hidden_size}{Recurrent hidden-state size.}
\item{layers}{Number of layers in the declared architecture.}
\item{bidirectional}{Whether the recurrent layer is bidirectional.}
\item{dilation_base}{Base for dilated-convolution dilation rates.}
\item{d_model}{Transformer model dimension.}
\item{heads}{Number of attention heads, or list of task heads for multitask architectures.}
\item{ff_dim}{Transformer feed-forward dimension.}
\item{patch_size}{Vision Transformer patch size.}
\item{latent_dim}{Latent-space dimension of the autoencoder declaration.}
\item{beta}{Weight of the Kullback-Leibler term in the variational autoencoder declaration.}
\item{base}{Base (pretrained) architecture declaration for transfer learning.}
\item{freeze_base}{Whether base-architecture weights are frozen in transfer learning.}
\item{unfreeze_last}{Number of final base layers unfrozen in transfer learning.}
\item{branches}{List of branch architecture declarations for multimodal fusion.}
\item{fusion}{Multimodal fusion mode; one of the choices shown in Usage.}
\item{shared}{Shared-trunk architecture declaration for multitask models.}
\item{loss_weights}{Optional per-task loss weights for multitask architectures.}
\item{name}{Name of the backend, metric, dataset, artifact, or pinned bundle, depending on the function.}
\item{lr}{Optimizer learning rate.}
\item{weight_decay}{Optimizer weight decay.}
\item{momentum}{Optimizer momentum.}
\item{monitor}{Quantity monitored by early stopping.}
\item{mode}{Mode name; one of the choices shown in Usage where choices are shown.}
\item{patience}{Early-stopping patience, in epochs.}
\item{min_delta}{Minimum improvement counted by early stopping.}
\item{restore_best}{Whether early stopping restores the best weights.}
\item{device}{Compute device policy or name (for example auto, cpu, cuda).}
\item{seed}{Random seed for reproducibility.}
\item{precision}{Numeric precision policy or name (for example float32, mixed16).}
\item{x}{Input object, predictor matrix/data frame, or result object, depending on the function; see the function list.}
\item{y}{Outcome vector aligned with x.}
\item{architecture}{Deep Learning architecture declaration, architecture name, or NULL for the default declaration, depending on the function.}
\item{validation}{Optional validation data for Deep Learning training.}
\item{validation_role}{Declared role of the validation data; final/external test data must not drive early stopping.}
\item{epochs}{Number of training epochs declared or executed.}
\item{batch_size}{Number of observations per batch (training or prediction).}
\item{optimizer}{Optimizer name or optimizer declaration created by smf_dl_optimizer().}
\item{scheduler}{Scheduler name or scheduler declaration created by smf_dl_scheduler().}
\item{early_stopping}{Early-stopping declaration created by smf_dl_early_stopping().}
\item{gradient_clip}{Gradient-clipping threshold, or NULL for no clipping.}
\item{checkpoint}{Checkpoint metadata object or checkpoint declaration; NULL when none is used.}
\item{callbacks}{List of training callbacks.}
\item{object}{Result, fit, or adapter object the function operates on.}
\item{newdata}{New data (matrix/data frame) for Deep Learning prediction or representation application.}
\item{path}{File or directory path; NULL uses the packaged/default location where applicable.}
\item{backend}{Backend name; one of the choices shown in Usage. Optional backends require their package to be installed.}
\item{metadata}{Named list of metadata attached to the object.}
\item{trusted}{Explicit trust declaration required before deserializing opaque state.}
\item{model}{Model specification component, or model object for checkpoint loading, depending on the function.}
\item{verify_hash}{Whether the checkpoint hash is verified before loading.}
\item{distribution}{Distribution name, distribution specification component, or prediction distribution object, depending on the function.}
\item{draws}{Number of posterior or Monte Carlo draws.}
\item{fits}{List of fitted Deep Learning models to combine into an ensemble.}
\item{seeds}{Seeds for ensemble members.}
\item{...}{Additional arguments passed to methods or to the underlying backend/adapter, as applicable to the function.}
\item{method}{Method name; one of the choices shown in Usage where choices are shown.}
\item{level}{Nominal interval/coverage level, between 0 and 1.}
\item{aleatoric}{Aleatoric (irreducible) uncertainty component, or NULL if not identified.}
\item{target_index}{Index of the output unit explained.}
\item{baseline}{Baseline input for Integrated Gradients; NULL uses the default baseline.}
\item{steps}{Number of integration steps for Integrated Gradients.}
\item{layer}{Layer identifier for Grad-CAM.}
\item{activation_adapter}{Optional adapter exposing activations for Grad-CAM; NULL when unavailable.}
}
\description{
Package-native declarations and optional execution interfaces introduced in version 0.6.0 for Deep Learning architectures, training, checkpoints, probabilistic prediction, uncertainty, and gradient-based explanations. Heavy backends remain optional.

Functions on this page:
\describe{
\item{\code{smf_dl_architecture()}}{Declare a Deep Learning architecture.}
\item{\code{smf_mlp()}}{Declare a multilayer perceptron.}
\item{\code{smf_cnn1d()}}{Declare a one-dimensional convolutional network.}
\item{\code{smf_cnn2d()}}{Declare a two-dimensional convolutional network.}
\item{\code{smf_rnn()}}{Declare a recurrent neural network.}
\item{\code{smf_lstm()}}{Declare an LSTM network.}
\item{\code{smf_gru()}}{Declare a GRU network.}
\item{\code{smf_tcn()}}{Declare a temporal convolutional network.}
\item{\code{smf_transformer()}}{Declare a Transformer encoder model.}
\item{\code{smf_vit()}}{Declare a Vision Transformer.}
\item{\code{smf_autoencoder()}}{Declare an autoencoder.}
\item{\code{smf_vae()}}{Declare a variational autoencoder.}
\item{\code{smf_transfer_learning()}}{Declare a transfer-learning architecture.}
\item{\code{smf_multimodal()}}{Declare a multimodal fusion architecture.}
\item{\code{smf_multitask()}}{Declare a multitask architecture.}
\item{\code{smf_dl_optimizer()}}{Define a Deep Learning optimizer.}
\item{\code{smf_dl_scheduler()}}{Define a Deep Learning learning-rate scheduler.}
\item{\code{smf_dl_early_stopping()}}{Define early stopping.}
\item{\code{smf_dl_device()}}{Resolve the Deep Learning device policy.}
\item{\code{smf_dl_determinism()}}{Declare the Deep Learning determinism policy.}
\item{\code{smf_dl_mixed_precision()}}{Declare mixed-precision policy.}
\item{\code{smf_dl_train()}}{Train a tabular Deep Learning model with torch.}
\item{\code{smf_dl_train_tensor()}}{Train an N-dimensional tensor Deep Learning model with torch.}
\item{\code{smf_dl_predict()}}{Predict with a tabular Deep Learning fit.}
\item{\code{smf_dl_predict_tensor()}}{Predict with a tensor Deep Learning fit.}
\item{\code{smf_dl_checkpoint()}}{Create checkpoint metadata.}
\item{\code{smf_dl_save_checkpoint()}}{Save a Deep Learning checkpoint.}
\item{\code{smf_dl_load_checkpoint()}}{Load a Deep Learning checkpoint with explicit trust.}
\item{\code{smf_dl_resume()}}{Resume a model from a trusted checkpoint.}
\item{\code{smf_dl_distributional_head()}}{Declare a probabilistic Deep Learning output head.}
\item{\code{smf_dl_mc_dropout()}}{Draw Monte Carlo dropout predictions.}
\item{\code{smf_dl_ensemble()}}{Fit or combine a Deep Learning ensemble.}
\item{\code{smf_dl_predict_distribution()}}{Predict a distribution from a Deep Learning uncertainty method.}
\item{\code{smf_dl_interval()}}{Extract predictive intervals from a Deep Learning distribution.}
\item{\code{smf_dl_uncertainty_decompose()}}{Decompose identifiable Deep Learning predictive uncertainty.}
\item{\code{smf_dl_saliency()}}{Compute input-gradient saliency.}
\item{\code{smf_dl_integrated_gradients()}}{Compute Integrated Gradients.}
\item{\code{smf_dl_gradient_x_input()}}{Compute gradient times input.}
\item{\code{smf_dl_gradcam()}}{Compute Grad-CAM when a compatible activation adapter is supplied.}
}
}
\details{
The API keeps scientific design, development-validation boundaries, reproducibility metadata, and non-causal explanation semantics explicit. Final or external test data must not drive early stopping or checkpoint selection. Backend checkpoint deserialization is blocked unless trust is explicitly declared (trusted = TRUE). Architecture, optimizer, scheduler, device, and determinism declarations are package-native and need no optional package; training, prediction, and gradient-based explanation execute through the optional torch backend and fail explicitly when torch is not installed, so they are declared here but not run in the examples.

This is a grouped reference page: Usage shows the exact signature of every function listed, and Arguments is the union of their parameters. Where a parameter name is reused, its description covers the common meaning and the function title above states its role in that function. Defaults are shown in Usage; choices shown as c(...) are matched against the first choice unless the function documents otherwise.
}
\value{Architecture declarations return S7 DLArchitecture objects; optimizer/scheduler/device/determinism declarations return portable lists or character values; training and prediction functions return package-native fit, prediction-distribution, interval, or explanation objects when the optional torch backend is available.}
\seealso{\link{smf_core_api}, \link{bayesian-conformal-070}, \link{tracking-persistence-080}}
\examples{
smf_mlp(input_dim = 4L, hidden = c(16L, 8L))
smf_cnn1d(input_shape = c(10L, 1L))
smf_lstm(input_size = 4L, hidden_size = 16L)
smf_transformer(input_size = 4L, d_model = 32L, heads = 4L)
smf_autoencoder(input_dim = 4L, latent_dim = 2L)
smf_dl_optimizer("adam", lr = 0.001)
smf_dl_scheduler("cosine")
smf_dl_early_stopping(patience = 5L)
smf_dl_device("cpu")
smf_dl_determinism("reproducible", seed = 42L)
smf_dl_distributional_head("gaussian")
## Training/prediction (smf_dl_train(), smf_dl_predict(), ...) require
## the optional torch package and are not run here.
}
\keyword{models}
