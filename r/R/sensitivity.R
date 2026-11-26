#' One-at-a-time weight sensitivity
#'
#' Multiplies the weight of one criterion by `1 + delta`, renormalizes all
#' weights, recomputes the block scores of one method and compares the block
#' ranking with the baseline ranking.
#'
#' @param fm A fuzzy decision matrix, see [fuzzy_matrix()].
#' @param weights Baseline criterion weights.
#' @param type Criterion directions.
#' @param method One of `"topsis"`, `"vikor"`, `"promethee"`, `"waspas"`.
#' @param delta Relative perturbations.
#' @param ... Further arguments passed to [mcdm_scores()].
#'
#' @return A data frame with the perturbed criterion, `delta`, the top block,
#'   whether it is unchanged, and the Spearman and Kendall correlations with the
#'   baseline ranking.
#' @export
oat_sensitivity <- function(fm, weights, type = NULL, method = "topsis",
                            delta = c(-0.5, -0.3, -0.1, 0.1, 0.3, 0.5), ...) {
  base <- mcdm_scores(fm, weights, type, methods = method, ...)$score[, 1]
  top0 <- names(which.max(base))
  out <- list()
  for (j in seq_along(weights)) {
    for (d in delta) {
      w <- weights
      w[j] <- w[j] * (1 + d)
      w <- w / sum(w)
      s <- mcdm_scores(fm, w, type, methods = method, ...)$score[, 1]
      out[[length(out) + 1]] <- data.frame(
        criterion = names(weights)[j] %||% j, delta = d, top = names(which.max(s)),
        top_unchanged = names(which.max(s)) == top0,
        spearman = suppressWarnings(stats::cor(base, s, method = "spearman")),
        kendall = suppressWarnings(stats::cor(base, s, method = "kendall")),
        stringsAsFactors = FALSE)
    }
  }
  do.call(rbind, out)
}

#' Rank acceptability under weight uncertainty
#'
#' Draws criterion weights from a Dirichlet distribution centred on the
#' baseline weights, `w ~ Dirichlet(concentration * w0)`, recomputes the block
#' scores of one method for every draw and reports how often every block
#' attains every rank, in the spirit of stochastic multicriteria acceptability
#' analysis (Lahdelma and Salminen 2010). Larger concentrations keep the draws
#' closer to the baseline weights; a concentration equal to the number of
#' criteria with equal baseline weights gives the uniform distribution on the
#' simplex.
#'
#' @inheritParams oat_sensitivity
#' @param n_draws Number of weight draws.
#' @param concentration Concentration of the Dirichlet distribution.
#' @param seed Optional seed.
#'
#' @return A list with the rank `acceptability` matrix (blocks by ranks), the
#'   probability that each block ranks first, the mean rank, and the mean
#'   Spearman correlation of the drawn rankings with the baseline ranking.
#' @export
rank_acceptability <- function(fm, weights, type = NULL, method = "topsis", n_draws = 2000,
                               concentration = 100, seed = NULL, ...) {
  B <- dim(fm)[1]
  blocks <- dimnames(fm)[[1]]
  base <- mcdm_scores(fm, weights, type, methods = method, ...)$score[, 1]
  .with_seed(seed, {
    ranks <- matrix(NA_integer_, n_draws, B, dimnames = list(NULL, blocks))
    rho <- numeric(n_draws)
    for (s in seq_len(n_draws)) {
      g <- stats::rgamma(length(weights), shape = concentration * weights / sum(weights))
      w <- g / sum(g)
      sc <- mcdm_scores(fm, w, type, methods = method, ...)$score[, 1]
      ranks[s, ] <- rank(-sc, ties.method = "first")
      rho[s] <- suppressWarnings(stats::cor(base, sc, method = "spearman"))
    }
    acc <- t(apply(ranks, 2, function(r) tabulate(r, B) / n_draws))
    dimnames(acc) <- list(blocks, paste0("rank", seq_len(B)))
    list(acceptability = acc, first = acc[, 1], mean_rank = colMeans(ranks),
         mean_spearman = mean(rho, na.rm = TRUE), concentration = concentration, method = method)
  })
}

#' Bootstrap intervals for weights
#'
#' Resamples the experts with replacement, repeats the derivation of the
#' criterion and the block weights in every resample and returns percentile
#' intervals and the probability that every block holds the largest weight.
#' The criterion weights are the weights that enter the block scores:
#' subjective, objective or combined, as `weights_source` of the control sets
#' them in [qmccm()].
#'
#' @param experts A `qmccm_experts` object.
#' @param control A [qmccm_control()] object. When the control holds one
#'   anchor per expert, the anchors follow the experts into every resample or
#'   reduced panel.
#' @param n_boot Number of bootstrap resamples.
#' @param level Confidence level of the percentile intervals.
#' @param seed Optional seed.
#'
#' @return A list with the bootstrap `block_weights` and `criterion_weights`
#'   matrices, interval tables for both, and the probability of rank one of
#'   every block.
#' @export
bootstrap_weights <- function(experts, control = qmccm_control(), n_boot = 1000, level = 0.95, seed = NULL) {
  n <- nrow(experts$rankings)
  type <- experts$design$criteria$type
  .anchor_subset(control$anchor, seq_len(n), n)
  .with_seed(seed, {
    bw <- cw <- NULL
    for (b in seq_len(n_boot)) {
      idx <- sample.int(n, n, replace = TRUE)
      fm <- fuzzy_matrix(experts, control$aggregation, control$spread, subset = idx)
      w <- .panel_weights(experts, idx, control, fm)
      ms <- mcdm_scores(fm, w, type, control$primary, control$reference, experts$design$scale,
                        control$vikor_v, control$waspas_lambda, control$promethee, control$normalization)
      bw <- rbind(bw, ms$weight[, 1])
      cw <- rbind(cw, w)
    }
    a <- (1 - level) / 2
    ci <- function(M) data.frame(id = colnames(M), mean = colMeans(M),
                                 lower = apply(M, 2, stats::quantile, a, names = FALSE),
                                 upper = apply(M, 2, stats::quantile, 1 - a, names = FALSE),
                                 stringsAsFactors = FALSE, row.names = NULL)
    top <- table(factor(colnames(bw)[apply(bw, 1, which.max)], levels = colnames(bw))) / n_boot
    list(block_weights = bw, criterion_weights = cw, block_intervals = ci(bw),
         criterion_intervals = ci(cw), top_probability = c(top), level = level)
  })
}

#' Leave-one-expert-out influence
#'
#' Removes each expert in turn, recomputes the block weights of the primary
#' method and reports the largest absolute change of a block weight and the
#' Spearman correlation of the block weights with the full-panel weights.
#'
#' @inheritParams bootstrap_weights
#'
#' @return A data frame with one row per expert.
#' @export
jackknife_weights <- function(experts, control = qmccm_control()) {
  n <- nrow(experts$rankings)
  type <- experts$design$criteria$type
  full <- .block_weight_vector(experts, seq_len(n), control)
  out <- lapply(seq_len(n), function(i) {
    w <- .block_weight_vector(experts, setdiff(seq_len(n), i), control)
    data.frame(expert = rownames(experts$rankings)[i], max_change = max(abs(w - full)),
               spearman = suppressWarnings(stats::cor(w, full, method = "spearman")),
               top = names(which.max(w)), stringsAsFactors = FALSE)
  })
  do.call(rbind, out)
}

.anchor_subset <- function(anchor, idx, n) {
  if (length(anchor) == 1L) return(anchor)
  if (length(anchor) != n) {
    stop("`anchor` needs one value for the panel or one value per expert.", call. = FALSE)
  }
  anchor[idx]
}

.panel_weights <- function(experts, idx, control, fm) {
  w <- criterion_weights(experts$criteria_ranks[idx, , drop = FALSE], control$criterion_mode,
                         .anchor_subset(control$anchor, idx, nrow(experts$criteria_ranks)), control$alpha)$weights
  if (control$weights_source == "subjective") return(w)
  wo <- objective_weights(defuzzify(fm), control$objective, experts$design$criteria$type)
  if (control$weights_source == "objective") wo else combine_weights(w, wo, control$combine)
}

.block_weight_vector <- function(experts, idx, control) {
  fm <- fuzzy_matrix(experts, control$aggregation, control$spread, subset = idx)
  w <- .panel_weights(experts, idx, control, fm)
  mcdm_scores(fm, w, experts$design$criteria$type, control$primary, control$reference, experts$design$scale,
              control$vikor_v, control$waspas_lambda, control$promethee, control$normalization)$weight[, 1]
}
