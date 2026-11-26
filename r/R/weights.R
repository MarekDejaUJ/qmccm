#' Weights from one ranking of criteria
#'
#' Turns a ranking of `J` criteria, with 1 for the most important, into
#' weights that sum to one.
#'
#' * `"blom"`: null-anchored normal-score weights. The criteria and a virtual
#'   criterion of no importance, placed below all of them, are scored as a
#'   ranking of `J + 1` objects by [blom_scores()]. The weight of a criterion is
#'   its normal-score distance from the virtual criterion,
#'   `w_j = (z_j - z_0) / sum(z_k - z_0)`. Because Blom scores are symmetric,
#'   the denominator equals `(J + 1) * |z_0|`, the most important criterion
#'   receives `2 / (J + 1)`, a criterion at the median receives `1 / (J + 1)`,
#'   and every weight is positive.
#' * `"geometric"`: weights proportional to `anchor^((z_j - z_W) / (z_B - z_W))`
#'   with Blom scores of the `J` criteria, where `z_B` and `z_W` are the scores
#'   of the best and the worst criterion. The ratio of the best to the worst
#'   weight equals `anchor`, and the weights are the unique solution of the
#'   Best-Worst Method for the vectors produced by [bwm_vectors()].
#' * `"rank_sum"`, `"rank_reciprocal"`, `"roc"`: the rank-sum, rank-reciprocal
#'   and rank-order-centroid surrogate weights.
#' * `"equal"`: equal weights.
#'
#' Ties, given as average ranks, receive the mean weight of the positions their
#' tie occupies.
#'
#' @param ranks A numeric vector of ranks of the criteria.
#' @param method One of `"blom"`, `"geometric"`, `"rank_sum"`,
#'   `"rank_reciprocal"`, `"roc"` or `"equal"`.
#' @param anchor Ratio of the weight of the best criterion to the weight of the
#'   worst criterion under `method = "geometric"`.
#' @inheritParams blom_scores
#'
#' @return A numeric vector of weights summing to one, named as `ranks`.
#' @examples
#' rank_weights(1:6, "blom")
#' rank_weights(1:6, "geometric")
#' rank_weights(1:6, "roc")
#' @export
rank_weights <- function(ranks, method = c("blom", "geometric", "rank_sum", "rank_reciprocal", "roc", "equal"),
                         anchor = 9, alpha = 3 / 8) {
  method <- match.arg(method)
  r <- as.numeric(ranks)
  if (anyNA(r)) stop("`ranks` must not contain missing values.", call. = FALSE)
  J <- length(r)
  w <- switch(method,
    blom = {
      z <- blom_scores(c(r, J + 1), alpha)
      d <- z[seq_len(J)] - z[J + 1]
      d / sum(d)
    },
    geometric = {
      if (anchor <= 1) stop("`anchor` must exceed 1.", call. = FALSE)
      z <- blom_scores(r, alpha)
      span <- max(z) - min(z)
      if (span < 1e-12) rep(1 / J, J) else {
        v <- anchor^((z - min(z)) / span)
        v / sum(v)
      }
    },
    rank_sum = {
      v <- J + 1 - r
      v / sum(v)
    },
    rank_reciprocal = {
      v <- .tie_mean(r, function(k) 1 / k)
      v / sum(v)
    },
    roc = {
      roc <- vapply(seq_len(J), function(k) sum(1 / (k:J)) / J, numeric(1))
      v <- .tie_mean(r, function(k) roc[k])
      v / sum(v)
    },
    equal = rep(1 / J, J)
  )
  names(w) <- names(ranks)
  w
}

.tie_mean <- function(r, f) {
  out <- numeric(length(r))
  for (v in unique(r)) {
    idx <- which(abs(r - v) < 1e-9)
    t <- length(idx)
    occupied <- round(v - (t - 1) / 2 + seq_len(t) - 1)
    out[idx] <- mean(vapply(occupied, f, numeric(1)))
  }
  out
}

#' Group criterion weights
#'
#' Computes the weights of every expert from the criterion ranks with
#' [rank_weights()] and aggregates them. Interval-type weights
#' (`"blom"`, `"rank_sum"`, `"roc"`, `"rank_reciprocal"`, `"equal"`) are averaged
#' arithmetically. Ratio-type weights (`"geometric"`) are aggregated by the
#' normalised geometric mean, which preserves the multiplicative consistency of
#' the individual comparison systems (Aczel and Saaty 1983).
#'
#' @param criteria_ranks A numeric matrix with one row per expert and one column
#'   per criterion.
#' @param mode A weighting method of [rank_weights()].
#' @param anchor Ratio of the best to the worst weight in the geometric mode:
#'   one value for the panel, or one value per expert, such as the
#'   best-to-worst comparison \eqn{a_{BW}} each expert states on the scale of
#'   the Best-Worst Method.
#' @param aggregation `"arithmetic"`, `"geometric"` or `NULL` for the default of
#'   the mode.
#' @inheritParams rank_weights
#'
#' @return An object of class `qmccm_weights` with the group `weights`, the
#'   `individual` weights, the settings and the Kendall concordance of the
#'   criterion ranks.
#' @examples
#' x <- simulate_experts(seed = 1)
#' criterion_weights(x$criteria_ranks, "blom")$weights
#' criterion_weights(x$criteria_ranks, "geometric",
#'                   anchor = c(9, 7, 8, 9, 6, 9, 7, 8, 9, 9, 5, 8, 7, 9, 8))$weights
#' @export
criterion_weights <- function(criteria_ranks, mode = c("blom", "geometric", "rank_sum", "rank_reciprocal", "roc", "equal"),
                              anchor = 9, alpha = 3 / 8, aggregation = NULL) {
  mode <- match.arg(mode)
  R <- as.matrix(criteria_ranks)
  if (!length(anchor) %in% c(1L, nrow(R))) {
    stop("`anchor` needs one value for the panel or one value per expert.", call. = FALSE)
  }
  a <- rep_len(anchor, nrow(R))
  W <- t(vapply(seq_len(nrow(R)), function(i) {
    rank_weights(R[i, ], method = mode, anchor = a[i], alpha = alpha)
  }, numeric(ncol(R))))
  dimnames(W) <- dimnames(R)
  if (is.null(aggregation)) aggregation <- if (mode == "geometric") "geometric" else "arithmetic"
  aggregation <- match.arg(aggregation, c("arithmetic", "geometric"))
  w <- if (aggregation == "geometric") exp(colMeans(log(W))) else colMeans(W)
  w <- w / sum(w)
  structure(list(weights = w, individual = W, mode = mode, anchor = anchor,
                 aggregation = aggregation, concordance = kendall_w(R)),
            class = "qmccm_weights")
}

#' @export
print.qmccm_weights <- function(x, ...) {
  cat("Criterion weights (", x$mode, ", ", x$aggregation, " aggregation)\n", sep = "")
  print(round(x$weights, 4))
  cat(sprintf("Kendall's W = %.3f, chi-square(%d) = %.2f, p = %.4f\n",
              x$concordance$W, x$concordance$df, x$concordance$statistic, x$concordance$p_value))
  invisible(x)
}

#' Kendall's coefficient of concordance
#'
#' Measures the agreement of `m` raters who rank the same `n` objects, with the
#' correction for tied ranks (Kendall and Babington Smith 1939). The statistic
#' `m (n - 1) W` is referred to a chi-square distribution with `n - 1` degrees of
#' freedom.
#'
#' @param ranks A numeric matrix with one row per rater and one column per
#'   object. Ties are average ranks.
#'
#' @return A list with `W`, `statistic`, `df` and `p_value`.
#' @examples
#' kendall_w(rbind(1:5, 1:5, c(2, 1, 3, 4, 5)))
#' @export
kendall_w <- function(ranks) {
  R <- as.matrix(ranks)
  m <- nrow(R)
  n <- ncol(R)
  S <- sum((colSums(R) - m * (n + 1) / 2)^2)
  ties <- sum(apply(R, 1, function(r) {
    t <- table(r)
    sum(t^3 - t)
  }))
  W <- 12 * S / (m^2 * (n^3 - n) - m * ties)
  stat <- m * (n - 1) * W
  list(W = W, statistic = stat, df = n - 1,
       p_value = stats::pchisq(stat, n - 1, lower.tail = FALSE))
}

#' Objective criterion weights
#'
#' Derives criterion weights from the dispersion of a crisp decision matrix of
#' blocks by criteria.
#'
#' Methods: `"entropy"` (Shannon entropy of column shares), `"critic"`
#' (standard deviation times conflict, Diakoulaki and colleagues), `"merec"`
#' (removal effects of criteria, Keshavarz-Ghorabaee and colleagues 2021),
#' `"cilos"` (criterion impact loss), `"idocriw"` (product of entropy and CILOS
#' weights), `"sd"`, `"variance"`, `"gini"`, `"angle"` and `"equal"`.
#'
#' @param x A numeric matrix with one row per block and one column per
#'   criterion, with positive entries.
#' @param method The objective weighting method.
#' @param type A character vector with `"max"` or `"min"` for every column.
#'
#' @return A numeric vector of weights summing to one.
#' @examples
#' x <- matrix(c(5, 6, 3, 4, 7, 2, 6, 5, 4), 3)
#' objective_weights(x, "entropy")
#' @export
objective_weights <- function(x, method = c("entropy", "critic", "merec", "cilos", "idocriw", "sd",
                                             "variance", "gini", "angle", "equal"),
                              type = rep("max", ncol(x))) {
  method <- match.arg(method)
  x <- as.matrix(x)
  storage.mode(x) <- "double"
  if (any(x <= 0, na.rm = TRUE)) stop("`x` must be positive.", call. = FALSE)
  n <- nrow(x)
  k <- ncol(x)
  minmax <- function(v, tp) {
    if (max(v) == min(v)) return(rep(1, length(v)))
    if (tp == "min") (max(v) - v) / (max(v) - min(v)) else (v - min(v)) / (max(v) - min(v))
  }
  w <- switch(method,
    equal = rep(1, k),
    entropy = {
      p <- sweep(x, 2, colSums(x), "/")
      e <- -colSums(ifelse(p > 0, p * log(p), 0)) / log(n)
      d <- 1 - e
      if (all(d <= 0)) rep(1, k) else d
    },
    critic = {
      r <- vapply(seq_len(k), function(j) minmax(x[, j], type[j]), numeric(n))
      s <- apply(r, 2, stats::sd)
      cm <- suppressWarnings(stats::cor(r))
      cm[is.na(cm)] <- 0
      s * colSums(1 - cm)
    },
    merec = {
      nij <- vapply(seq_len(k), function(j) {
        if (type[j] == "max") min(x[, j]) / x[, j] else x[, j] / max(x[, j])
      }, numeric(n))
      a <- abs(log(nij))
      s0 <- log(1 + rowSums(a) / k)
      vapply(seq_len(k), function(j) sum(abs(log(1 + rowSums(a[, -j, drop = FALSE]) / k) - s0)), numeric(1))
    },
    cilos = .cilos(x, type),
    idocriw = {
      we <- objective_weights(x, "entropy", type)
      wc <- objective_weights(x, "cilos", type)
      we * wc
    },
    sd = apply(x, 2, stats::sd),
    variance = apply(vapply(seq_len(k), function(j) minmax(x[, j], "max"), numeric(n)), 2, stats::var),
    gini = apply(x, 2, function(v) sum(abs(outer(v, v, "-"))) / (2 * length(v)^2 * mean(v))),
    angle = {
      p <- sweep(x, 2, colSums(x), "/")
      ref <- rep(1 / n, n)
      apply(p, 2, function(v) acos(min(1, sum(v * ref) / (sqrt(sum(v^2)) * sqrt(sum(ref^2))))))
    }
  )
  if (sum(w) <= 0) w <- rep(1, k)
  w <- w / sum(w)
  names(w) <- colnames(x)
  w
}

.cilos <- function(x, type) {
  k <- ncol(x)
  xc <- x
  for (j in seq_len(k)) if (type[j] == "min") xc[, j] <- min(x[, j]) / x[, j]
  r <- sweep(xc, 2, colSums(xc), "/")
  a <- r[apply(r, 2, which.max), , drop = FALSE]
  d <- diag(a)
  p <- sweep(sweep(a, 2, d, "-") * -1, 2, d, "/")
  f <- p
  diag(f) <- -colSums(p) + diag(p)
  v <- svd(f)$v[, k]
  abs(v)
}

#' Combine subjective and objective weights
#'
#' @param subjective,objective Numeric weight vectors of equal length.
#' @param method `"multiplicative"`, the normalised product, under which a
#'   criterion is influential only when it is both judged important and
#'   informative, or `"average"`, the arithmetic mean.
#'
#' @return A numeric vector of weights summing to one.
#' @examples
#' combine_weights(c(0.5, 0.3, 0.2), c(0.2, 0.3, 0.5))
#' @export
combine_weights <- function(subjective, objective, method = c("multiplicative", "average")) {
  method <- match.arg(method)
  if (length(subjective) != length(objective)) stop("Weight vectors differ in length.", call. = FALSE)
  w <- if (method == "multiplicative") subjective * objective else (subjective + objective) / 2
  w <- w / sum(w)
  names(w) <- names(subjective) %||% names(objective)
  w
}

`%||%` <- function(x, y) if (is.null(x)) y else x
